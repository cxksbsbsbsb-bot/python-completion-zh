use crate::{
    imported_library,
    library::library_doc_for_kind,
    python_source::{SourceIndex, SourceQuery},
};
use std::{
    cell::Cell,
    ffi::{c_void, CStr},
    ptr::null_mut,
    rc::Rc,
    slice, str,
};

type Env = *mut c_void;
type Value = *mut c_void;
type Reference = *mut c_void;
type Status = i32;
type Finalizer = unsafe extern "C" fn(Env, *mut c_void, *mut c_void);

// The assembly entry point resolves these Node-API functions in the extension
// host. No Node or Electron headers or import libraries are needed to build.
extern "C" {
    static api_get_global: unsafe extern "C" fn(Env, *mut Value) -> Status;
    static api_get_named_property:
        unsafe extern "C" fn(Env, Value, *const u8, *mut Value) -> Status;
    static api_call_function:
        unsafe extern "C" fn(Env, Value, Value, usize, *const Value, *mut Value) -> Status;
    static api_new_instance:
        unsafe extern "C" fn(Env, Value, usize, *const Value, *mut Value) -> Status;
    static api_create_reference: unsafe extern "C" fn(Env, Value, u32, *mut Reference) -> Status;
    static api_get_reference_value: unsafe extern "C" fn(Env, Reference, *mut Value) -> Status;
    static api_get_value_uint32: unsafe extern "C" fn(Env, Value, *mut u32) -> Status;
    static api_get_value_string_utf8:
        unsafe extern "C" fn(Env, Value, *mut u8, usize, *mut usize) -> Status;
    static api_create_string_utf8:
        unsafe extern "C" fn(Env, *const u8, usize, *mut Value) -> Status;
    static api_create_external:
        unsafe extern "C" fn(Env, *mut c_void, Finalizer, *mut c_void, *mut Value) -> Status;
    static api_get_value_external: unsafe extern "C" fn(Env, Value, *mut *mut c_void) -> Status;
}

thread_local! {
    // WeakMap keys are TextDocument objects. A reopened URI gets a new key even
    // if its version number repeats. The external value owns the native index.
    static DOCUMENT_CACHE: Cell<(Env, Reference)> = const { Cell::new((null_mut(), null_mut())) };
}

struct CachedSource {
    version: u32,
    library_revision: u64,
    index: Rc<SourceIndex>,
}

pub struct EditorQuery {
    index: Rc<SourceIndex>,
    source: SourceQuery,
}

#[repr(C)]
pub struct QualifiedName {
    bytes: [u8; 128],
    length: u32,
    qualified: u32,
}

unsafe fn property(env: Env, object: Value, name: &[u8]) -> Option<Value> {
    let mut value = null_mut();
    (api_get_named_property(env, object, name.as_ptr(), &mut value) == 0).then_some(value)
}

unsafe fn method(env: Env, object: Value, name: &[u8], args: &[Value]) -> Option<Value> {
    let function = property(env, object, name)?;
    let mut value = null_mut();
    (api_call_function(env, object, function, args.len(), args.as_ptr(), &mut value) == 0)
        .then_some(value)
}

unsafe fn construct(env: Env, constructor: Value, args: &[Value]) -> Option<Value> {
    let mut value = null_mut();
    (api_new_instance(env, constructor, args.len(), args.as_ptr(), &mut value) == 0)
        .then_some(value)
}

unsafe fn number(env: Env, object: Value, name: &[u8]) -> Option<usize> {
    let mut value = 0;
    (api_get_value_uint32(env, property(env, object, name)?, &mut value) == 0)
        .then_some(value as usize)
}

unsafe fn string(env: Env, text: &str) -> Option<Value> {
    let mut value = null_mut();
    (api_create_string_utf8(env, text.as_ptr(), text.len(), &mut value) == 0).then_some(value)
}

unsafe fn document_text(env: Env, document: Value) -> Option<String> {
    let value = method(env, document, b"getText\0", &[])?;
    let mut length = 0;
    if api_get_value_string_utf8(env, value, null_mut(), 0, &mut length) != 0 {
        return None;
    }
    let capacity = length.checked_add(1)?;
    let mut bytes = Vec::<u8>::new();
    bytes.try_reserve_exact(capacity).ok()?;
    let mut written = 0;
    if api_get_value_string_utf8(env, value, bytes.as_mut_ptr(), capacity, &mut written) != 0
        || written != length
    {
        return None;
    }
    bytes.set_len(written);
    // napi_get_value_string_utf8 produces UTF-8, replacing lone UTF-16 surrogates.
    Some(String::from_utf8_unchecked(bytes))
}

unsafe fn cache(env: Env) -> Option<Value> {
    DOCUMENT_CACHE.with(|cache| {
        let (owner, reference) = cache.get();
        let mut value = null_mut();
        if env == owner
            && !reference.is_null()
            && api_get_reference_value(env, reference, &mut value) == 0
            && !value.is_null()
        {
            return Some(value);
        }
        let mut global = null_mut();
        if api_get_global(env, &mut global) != 0 {
            return None;
        }
        let map = construct(env, property(env, global, b"WeakMap\0")?, &[])?;
        let mut reference = null_mut();
        if api_create_reference(env, map, 1, &mut reference) != 0 {
            return None;
        }
        cache.set((env, reference));
        Some(map)
    })
}

unsafe extern "C" fn release_cached_source(_env: Env, source: *mut c_void, _hint: *mut c_void) {
    drop(Box::from_raw(source.cast::<CachedSource>()));
}

unsafe fn index(env: Env, document: Value, version: u32) -> Option<Rc<SourceIndex>> {
    let library_revision = imported_library::revision();
    let map = cache(env)?;
    let previous = method(env, map, b"get\0", &[document])?;
    let mut external = null_mut();
    if api_get_value_external(env, previous, &mut external) == 0 && !external.is_null() {
        let cached = &*external.cast::<CachedSource>();
        if cached.version == version && cached.library_revision == library_revision {
            return Some(Rc::clone(&cached.index));
        }
    }
    let index = Rc::new(SourceIndex::parse(document_text(env, document)?));
    if !external.is_null() {
        // Keep one native index per open document rather than retaining all
        // edited versions until V8's next collection cycle.
        let cached = &mut *external.cast::<CachedSource>();
        cached.version = version;
        cached.library_revision = library_revision;
        cached.index = Rc::clone(&index);
        return Some(index);
    }
    let native = Box::into_raw(Box::new(CachedSource {
        version,
        library_revision,
        index: Rc::clone(&index),
    }));
    let mut value = null_mut();
    if api_create_external(
        env,
        native.cast(),
        release_cached_source,
        null_mut(),
        &mut value,
    ) == 0
    {
        method(env, map, b"set\0", &[document, value])?;
    } else {
        drop(Box::from_raw(native));
    }
    Some(index)
}

#[no_mangle]
pub unsafe extern "C" fn editor_query(
    env: Env,
    document: Value,
    position: Value,
    version: u32,
    receiver: *mut QualifiedName,
) -> *mut EditorQuery {
    let Some(index) = index(env, document, version) else {
        return null_mut();
    };
    let (Some(line), Some(character)) = (
        number(env, position, b"line\0"),
        number(env, position, b"character\0"),
    ) else {
        return null_mut();
    };
    let source = index.query(line, character);
    let receiver = &mut *receiver;
    receiver.qualified = u32::from(source.qualified);
    if let Some(owner) = source.module.as_ref().filter(|value| value.len() < 128) {
        receiver.bytes[..owner.len()].copy_from_slice(owner.as_bytes());
        receiver.bytes[owner.len()] = b'.';
        receiver.length = (owner.len() + 1) as u32;
    }
    Box::into_raw(Box::new(EditorQuery { index, source }))
}

#[no_mangle]
pub unsafe extern "C" fn editor_release_query(query: *mut EditorQuery) {
    if !query.is_null() {
        drop(Box::from_raw(query));
    }
}

enum LibraryNote {
    BuiltIn(&'static str),
    Imported(Rc<str>),
}

fn library_text(module: &str, member: &str, kind: u32) -> Option<LibraryNote> {
    if let Some(note) = imported_library::documentation(module, member, kind) {
        return Some(LibraryNote::Imported(note));
    }
    let data = library_doc_for_kind(module, member, kind);
    if data.is_null() {
        return None;
    }
    unsafe {
        CStr::from_ptr(data.cast())
            .to_str()
            .ok()
            .map(LibraryNote::BuiltIn)
    }
}

impl EditorQuery {
    fn library(&self, name: &str, kind: u32) -> Option<LibraryNote> {
        // Match the original kind before Chinese-only mode marks the item as User.
        if let Some(module) = &self.source.module {
            let direct = library_text(module, name, kind);
            if direct.is_none() && kind == 8 {
                return library_text(&format!("{module}.{name}"), "", kind);
            }
            return direct;
        }
        if self.source.qualified {
            return None;
        }
        if let Some(origin) = self.index.origin(&self.source, name) {
            if kind == 8 {
                return library_text(origin, "", kind);
            }
            let (module, member) = origin.rsplit_once('.')?;
            return library_text(module, member, kind);
        }
        if kind == 8 && !self.index.is_bound(&self.source, name) {
            return library_text(name, "", kind);
        }
        None
    }
}

unsafe fn append_text(env: Env, markdown: Value, text: &str) -> Option<()> {
    method(env, markdown, b"appendText\0", &[string(env, text)?])?;
    Some(())
}

unsafe fn render_documentation(
    env: Env,
    markdown: Value,
    library: Option<LibraryNote>,
    comment: Option<&str>,
) -> Option<Value> {
    const COMMENT_HEADING: &str = "**首次定义注释**\n\n";
    let result = match library {
        Some(LibraryNote::Imported(note)) => {
            let result = construct(env, markdown, &[])?;
            append_text(env, result, &note)?;
            if comment.is_some() {
                let heading = string(env, &format!("\n\n{COMMENT_HEADING}"))?;
                method(env, result, b"appendMarkdown\0", &[heading])?;
            }
            result
        }
        Some(LibraryNote::BuiltIn(note)) => {
            let initial = match comment {
                Some(_) => string(env, &format!("{note}\n\n{COMMENT_HEADING}"))?,
                None => string(env, note)?,
            };
            construct(env, markdown, &[initial])?
        }
        None if comment.is_some() => construct(env, markdown, &[string(env, COMMENT_HEADING)?])?,
        None => return None,
    };
    if let Some(comment) = comment {
        append_text(env, result, comment)?;
    }
    Some(result)
}

#[no_mangle]
pub unsafe extern "C" fn editor_documentation(
    env: Env,
    query: *const EditorQuery,
    markdown: Value,
    name: *const u8,
    length: usize,
    kind: u32,
) -> Value {
    let Some(query) = query.as_ref() else {
        return null_mut();
    };
    let Ok(name) = str::from_utf8(slice::from_raw_parts(name, length)) else {
        return null_mut();
    };
    let comment = if !query.source.qualified && matches!(kind, 4 | 5 | 8 | 9 | 11 | 20) {
        query.index.comment(&query.source, name)
    } else {
        None
    };
    render_documentation(env, markdown, query.library(name, kind), comment).unwrap_or(null_mut())
}
