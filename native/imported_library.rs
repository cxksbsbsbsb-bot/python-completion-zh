use std::{
    cell::RefCell,
    collections::{BTreeMap, HashMap, HashSet},
    fs::{self, File, OpenOptions},
    io::{self, Read, Write},
    path::{Path, PathBuf},
    rc::Rc,
    str,
    sync::atomic::{AtomicU64, Ordering},
};

const PACK_FOLDER: &str = "imported-libraries";
const MAX_PACK_BYTES: usize = 2 * 1024 * 1024;
const MAX_STORAGE_BYTES: usize = 16 * 1024 * 1024;
const MAX_PACKS: usize = 64;
const MAX_PACK_ENTRIES: usize = 8192;
const MAX_STORAGE_ENTRIES: usize = 32_768;
const MAX_NAME_BYTES: usize = 128;
const MAX_STEM_BYTES: usize = 100;
const MAX_PROSE_BYTES: usize = 4096;

static TEMP_SEQUENCE: AtomicU64 = AtomicU64::new(0);

thread_local! {
    // Editor and command callbacks run on the same extension-host thread.
    static STATE: RefCell<State> = RefCell::new(State::default());
}

pub struct ImportSummary {
    pub entries: usize,
    pub libraries: usize,
}

#[derive(Clone, Copy, PartialEq, Eq)]
enum Kind {
    Module,
    Callable,
    Class,
    Attribute,
    CallableValue,
    Exact(u32),
}

impl Kind {
    fn parse(name: &str) -> Option<Self> {
        Some(match name {
            "module" => Self::Module,
            "function" | "method" => Self::Callable,
            "class" => Self::Class,
            "constant" | "property" | "attribute" | "variable" | "field" => Self::Attribute,
            "callable" => Self::CallableValue,
            "text" => Self::Exact(0),
            "constructor" => Self::Exact(3),
            "interface" => Self::Exact(7),
            "unit" => Self::Exact(10),
            "value" => Self::Exact(11),
            "enum" => Self::Exact(12),
            "keyword" => Self::Exact(13),
            "snippet" => Self::Exact(14),
            "color" => Self::Exact(15),
            "file" => Self::Exact(16),
            "reference" | "ref" => Self::Exact(17),
            "folder" => Self::Exact(18),
            "enum_member" => Self::Exact(19),
            "struct" => Self::Exact(21),
            "event" => Self::Exact(22),
            "operator" => Self::Exact(23),
            "type_parameter" => Self::Exact(24),
            "user" => Self::Exact(25),
            "issue" => Self::Exact(26),
            _ => return None,
        })
    }

    fn accepts(self, completion_kind: u32) -> bool {
        match self {
            Self::Module => completion_kind == 8,
            Self::Callable => matches!(completion_kind, 1 | 2),
            Self::Class => matches!(completion_kind, 3 | 6),
            Self::Attribute => matches!(completion_kind, 4 | 5 | 9 | 19 | 20),
            Self::CallableValue => matches!(completion_kind, 1 | 2 | 4 | 5 | 9 | 20),
            Self::Exact(kind) => completion_kind == kind,
        }
    }
}

#[derive(Clone)]
struct Entry {
    kind: Kind,
    prose: Rc<str>,
}

struct Record {
    module: Rc<str>,
    member: Rc<str>,
    entry: Entry,
}

struct Pack {
    bytes: usize,
    records: Vec<Record>,
}

type EntryTable = HashMap<Rc<str>, HashMap<Rc<str>, Entry>>;

#[derive(Default)]
struct State {
    directory: Option<PathBuf>,
    packs: BTreeMap<String, Pack>,
    effective: EntryTable,
    nested_modules: HashMap<Rc<str>, HashMap<Rc<str>, Rc<str>>>,
    revision: u64,
}

impl State {
    fn rebuild(&mut self) -> usize {
        let mut effective = EntryTable::new();
        for pack in self.packs.values() {
            for record in &pack.records {
                effective
                    .entry(Rc::clone(&record.module))
                    .or_default()
                    .insert(Rc::clone(&record.member), record.entry.clone());
            }
        }

        let mut nested_modules = HashMap::<Rc<str>, HashMap<Rc<str>, Rc<str>>>::new();
        for (module, entries) in &effective {
            if let (Some((owner, member)), Some(summary)) = (module.rsplit_once('.'), entries.get("")) {
                nested_modules
                    .entry(Rc::from(owner))
                    .or_default()
                    .insert(Rc::from(member), Rc::clone(&summary.prose));
            }
        }
        let count = effective.values().map(HashMap::len).sum();
        self.effective = effective;
        self.nested_modules = nested_modules;
        self.revision = self.revision.wrapping_add(1);
        count
    }

    fn entry(&self, module: &str, member: &str) -> Option<&Entry> {
        self.effective.get(module)?.get(member)
    }
}

pub fn initialize(storage: &Path) -> Result<usize, String> {
    let directory = storage.join(PACK_FOLDER);
    let packs = load_packs(&directory)?;
    Ok(STATE.with(|cell| {
        let mut state = cell.borrow_mut();
        state.directory = Some(directory);
        state.packs = packs;
        state.rebuild()
    }))
}

pub fn import_file(source: &Path) -> Result<ImportSummary, String> {
    let name = PackName::from_source(source)?;
    let bytes = read_pack(source)?;
    let pack = parse_pack(&bytes)?;
    let summary = ImportSummary {
        entries: pack.records.len(),
        libraries: pack
            .records
            .iter()
            .map(|record| record.module.split('.').next().unwrap_or_default())
            .collect::<HashSet<_>>()
            .len(),
    };

    STATE.with(|cell| {
        let mut state = cell.borrow_mut();
        let directory = state.directory.as_ref().ok_or("导入词库的存储目录尚未初始化.")?;
        check_capacity(&state.packs, &name.basename, &pack)?;
        persist_pack(directory, &name.on_disk(), &bytes)?;
        state.packs.insert(name.basename, pack);
        state.rebuild();
        Ok(summary)
    })
}

pub fn documentation(module: &str, member: &str, kind: u32) -> Option<Rc<str>> {
    STATE.with(|cell| {
        let state = cell.borrow();
        if let Some(entry) = state.entry(module, member).filter(|entry| entry.kind.accepts(kind)) {
            return Some(Rc::clone(&entry.prose));
        }
        if kind == 8 {
            return state.nested_modules.get(module)?.get(member).cloned();
        }
        None
    })
}

pub fn revision() -> u64 {
    STATE.with(|cell| cell.borrow().revision)
}

pub fn is_class(qualified: &str) -> bool {
    let Some((module, member)) = qualified.rsplit_once('.') else {
        return false;
    };
    STATE.with(|cell| {
        cell.borrow()
            .entry(module, member)
            .is_some_and(|entry| entry.kind == Kind::Class)
    })
}

struct PackName {
    stem: String,
    extension: &'static str,
    basename: String,
}

impl PackName {
    fn from_source(path: &Path) -> Result<Self, String> {
        let extension = path
            .extension()
            .and_then(|extension| extension.to_str())
            .and_then(pack_extension)
            .ok_or("请选择 .s 或 .inc 格式的词库文件.")?;
        let stem = path
            .file_stem()
            .and_then(|stem| stem.to_str())
            .map(str::to_lowercase)
            .filter(|stem| !stem.is_empty() && stem.len() <= MAX_STEM_BYTES)
            .ok_or("词库文件名无效或过长.")?;
        Ok(Self::new(stem, extension))
    }

    fn from_disk(filename: &str) -> Option<Self> {
        let (encoded, extension) = filename.strip_prefix("pack-")?.rsplit_once('.')?;
        let extension = pack_extension(extension)?;
        if encoded.is_empty() || encoded.len() > MAX_STEM_BYTES * 2 || encoded.len() % 2 != 0 {
            return None;
        }
        let bytes: Option<Vec<_>> = encoded
            .as_bytes()
            .chunks_exact(2)
            .map(|pair| Some((hex_value(pair[0])? << 4) | hex_value(pair[1])?))
            .collect();
        let stem = String::from_utf8(bytes?).ok()?;
        if stem != stem.to_lowercase() {
            return None;
        }
        let name = Self::new(stem, extension);
        (name.on_disk() == filename).then_some(name)
    }

    fn new(stem: String, extension: &'static str) -> Self {
        let basename = format!("{stem}.{extension}");
        Self { stem, extension, basename }
    }

    fn on_disk(&self) -> String {
        // Only safe ASCII reaches a managed filename. Chinese filenames and
        // case-insensitive replacements have the same identity on restart.
        const HEX: &[u8; 16] = b"0123456789abcdef";
        let mut encoded = String::with_capacity(5 + self.stem.len() * 2 + 4);
        encoded.push_str("pack-");
        for byte in self.stem.bytes() {
            encoded.push(HEX[(byte >> 4) as usize] as char);
            encoded.push(HEX[(byte & 15) as usize] as char);
        }
        encoded.push('.');
        encoded.push_str(self.extension);
        encoded
    }
}

fn pack_extension(extension: &str) -> Option<&'static str> {
    if extension.eq_ignore_ascii_case("s") {
        Some("s")
    } else if extension.eq_ignore_ascii_case("inc") {
        Some("inc")
    } else {
        None
    }
}

fn hex_value(byte: u8) -> Option<u8> {
    match byte {
        b'0'..=b'9' => Some(byte - b'0'),
        b'a'..=b'f' => Some(byte - b'a' + 10),
        _ => None,
    }
}

fn load_packs(directory: &Path) -> Result<BTreeMap<String, Pack>, String> {
    let files = match fs::read_dir(directory) {
        Ok(files) => files,
        Err(error) if error.kind() == io::ErrorKind::NotFound => return Ok(BTreeMap::new()),
        Err(error) => return Err(format!("无法打开导入词库目录. {error}")),
    };

    let mut candidates = BTreeMap::new();
    for candidate in files {
        let candidate = candidate.map_err(|error| format!("无法读取导入词库目录. {error}"))?;
        let filename = candidate.file_name();
        let Some(name) = filename.to_str().and_then(PackName::from_disk) else {
            continue;
        };
        candidates.insert(name.basename, candidate);
    }

    // Read the valid peers even if an individual stored file was damaged.
    // A later import with the same normalized filename can replace it.
    let mut packs = BTreeMap::new();
    for (basename, file) in candidates {
        if packs.len() == MAX_PACKS {
            break;
        }
        if !file.file_type().is_ok_and(|file_type| file_type.is_file()) {
            continue;
        }
        let Ok(pack) = read_pack(&file.path()).and_then(|bytes| parse_pack(&bytes)) else {
            continue;
        };
        if check_capacity(&packs, &basename, &pack).is_ok() {
            packs.insert(basename, pack);
        }
    }
    Ok(packs)
}

fn check_capacity(packs: &BTreeMap<String, Pack>, replacing: &str, incoming: &Pack) -> Result<(), String> {
    let mut count = 1;
    let mut entries = incoming.records.len();
    let mut bytes = incoming.bytes;
    for (name, existing) in packs {
        if name != replacing {
            count += 1;
            entries += existing.records.len();
            bytes += existing.bytes;
        }
    }
    if count > MAX_PACKS || entries > MAX_STORAGE_ENTRIES || bytes > MAX_STORAGE_BYTES {
        return Err(format!(
            "词库总量超过上限. 最多 {MAX_PACKS} 个文件, {MAX_STORAGE_ENTRIES} 条记录, 共 16 MiB."
        ));
    }
    Ok(())
}

fn read_pack(path: &Path) -> Result<Vec<u8>, String> {
    let metadata = fs::metadata(path).map_err(|error| format!("无法打开词库文件. {error}"))?;
    if !metadata.is_file() {
        return Err("请选择普通词库文件.".to_owned());
    }
    if metadata.len() > MAX_PACK_BYTES as u64 {
        return Err("单个词库文件不能超过 2 MiB.".to_owned());
    }
    let mut bytes = Vec::with_capacity(metadata.len() as usize);
    File::open(path)
        .and_then(|file| file.take(MAX_PACK_BYTES as u64 + 1).read_to_end(&mut bytes))
        .map_err(|error| format!("无法读取词库文件. {error}"))?;
    if bytes.len() > MAX_PACK_BYTES {
        return Err("单个词库文件不能超过 2 MiB.".to_owned());
    }
    Ok(bytes)
}

struct PendingFile {
    path: PathBuf,
    committed: bool,
}

impl Drop for PendingFile {
    fn drop(&mut self) {
        if !self.committed {
            let _ = fs::remove_file(&self.path);
        }
    }
}

fn persist_pack(directory: &Path, filename: &str, bytes: &[u8]) -> Result<(), String> {
    fs::create_dir_all(directory).map_err(|error| format!("无法创建导入词库目录. {error}"))?;
    for _ in 0..32 {
        let sequence = TEMP_SEQUENCE.fetch_add(1, Ordering::Relaxed);
        let path = directory.join(format!(".pending-{}-{sequence}.tmp", std::process::id()));
        let mut file = match OpenOptions::new().write(true).create_new(true).open(&path) {
            Ok(file) => file,
            Err(error) if error.kind() == io::ErrorKind::AlreadyExists => continue,
            Err(error) => return Err(format!("无法暂存导入词库. {error}")),
        };
        let mut pending = PendingFile { path, committed: false };
        let written = file.write_all(bytes).and_then(|()| file.sync_all());
        drop(file);
        written.map_err(|error| format!("无法保存导入词库内容. {error}"))?;

        // Both paths are in the same directory. A failed rename leaves the old
        // pack and the in-memory table untouched.
        fs::rename(&pending.path, directory.join(filename))
            .map_err(|error| format!("无法替换保存的词库. {error}"))?;
        pending.committed = true;
        return Ok(());
    }
    Err("无法取得可用的词库暂存文件名.".to_owned())
}

fn parse_pack(bytes: &[u8]) -> Result<Pack, String> {
    let text = str::from_utf8(bytes).map_err(|error| {
        let line = bytes[..error.valid_up_to()].iter().filter(|byte| **byte == b'\n').count() + 1;
        format!("第 {line} 行包含无效的 UTF-8 字节.")
    })?;
    let text = text.strip_prefix('\u{feff}').unwrap_or(text);
    let mut records = Vec::new();
    let mut original_lines = HashMap::new();

    for (index, line) in text.lines().enumerate() {
        let number = index + 1;
        let line = horizontal_space(line);
        if line.is_empty() || line.starts_with('#') {
            continue;
        }
        if records.len() == MAX_PACK_ENTRIES {
            return Err(format!("第 {number} 行超出单个词库的 {MAX_PACK_ENTRIES} 条记录上限."));
        }
        let record = parse_record(line).map_err(|error| format!("第 {number} 行{error}"))?;
        let key = (Rc::clone(&record.module), Rc::clone(&record.member));
        if let Some(previous) = original_lines.insert(key, number) {
            return Err(format!("第 {number} 行与第 {previous} 行定义了同一模块成员."));
        }
        records.push(record);
    }

    if records.is_empty() {
        return Err("词库中没有可导入的 .asciz 记录.".to_owned());
    }
    Ok(Pack { bytes: bytes.len(), records })
}

fn horizontal_space(text: &str) -> &str {
    text.trim_start_matches([' ', '\t'])
}

fn parse_record(line: &str) -> Result<Record, &'static str> {
    let mut rest = line.strip_prefix(".asciz").ok_or("需要以 .asciz 开头.")?;
    if !rest.starts_with([' ', '\t']) {
        return Err("中的 .asciz 后面需要空格.");
    }
    let module = quoted_value(&mut rest)?;
    comma(&mut rest)?;
    let member = quoted_value(&mut rest)?;
    comma(&mut rest)?;
    let kind = quoted_value(&mut rest)?;
    comma(&mut rest)?;
    let prose = quoted_value(&mut rest)?;
    let trailing = horizontal_space(rest);
    if !trailing.is_empty() && !trailing.starts_with('#') {
        return Err("只能包含 4 个双引号字段, 字段后可加 # 注释.");
    }
    let kind = Kind::parse(&kind).ok_or("的补全种类无效.")?;
    if module.len() > MAX_NAME_BYTES || !module.split('.').all(identifier) {
        return Err("的模块或类路径无效. 使用以点分隔的标识符.");
    }
    if member.len() > MAX_NAME_BYTES || (!member.is_empty() && !identifier(&member)) {
        return Err("的成员名无效. 请填写一个标识符.");
    }
    if member.is_empty() && kind != Kind::Module {
        return Err("的成员名为空. 只有 module 记录可以省略成员名.");
    }
    if prose.len() > MAX_PROSE_BYTES {
        return Err("的说明超过 4096 个 UTF-8 字节.");
    }
    if !prose.chars().any(is_han) {
        return Err("的说明至少要包含一个汉字.");
    }
    Ok(Record {
        module: Rc::from(module),
        member: Rc::from(member),
        entry: Entry { kind, prose: Rc::from(prose) },
    })
}

fn identifier(text: &str) -> bool {
    let mut chars = text.chars();
    chars.next().is_some_and(|first| first == '_' || first.is_alphabetic())
        && chars.all(|next| next == '_' || next.is_alphabetic() || next.is_ascii_digit())
}

fn is_han(character: char) -> bool {
    matches!(character as u32, 0x3400..=0x4dbf | 0x4e00..=0x9fff | 0xf900..=0xfaff | 0x20000..=0x323af)
}

fn comma(rest: &mut &str) -> Result<(), &'static str> {
    *rest = horizontal_space(rest).strip_prefix(',').ok_or("的字段之间缺少逗号.")?;
    Ok(())
}

fn quoted_value(rest: &mut &str) -> Result<String, &'static str> {
    let text = horizontal_space(rest).strip_prefix('"').ok_or("缺少双引号字段.")?;
    let mut chars = text.char_indices();
    let mut value = String::new();
    while let Some((index, character)) = chars.next() {
        match character {
            '"' => {
                *rest = &text[index + 1..];
                return Ok(value);
            }
            '\\' => {
                let escape = chars.next().ok_or("的反斜杠转义不完整.")?.1;
                value.push(match escape {
                    '"' | '\\' => escape,
                    'n' => '\n',
                    'r' => '\r',
                    't' => '\t',
                    _ => return Err("包含不支持的字符串转义. 支持双引号, 反斜杠, 换行和制表符."),
                });
            }
            control if control.is_control() => return Err("含有未转义的控制字符."),
            _ => value.push(character),
        }
    }
    Err("的双引号没有结束.")
}
