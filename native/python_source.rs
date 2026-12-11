use std::{borrow::Cow, collections::HashMap, ops::Range};

type Span = Range<usize>;

pub struct SourceIndex {
    source: String,
    lines: Vec<usize>,
    scopes: Vec<Scope>,
    imports: Vec<ImportSite>,
}

struct Scope {
    parent: usize,
    indent: usize,
    span: Span,
    class: bool,
    names: HashMap<String, Binding>,
    redirects: HashMap<String, usize>,
}

struct Binding {
    first: Definition,
    reassignments: Vec<Definition>,
}

struct Definition {
    visible_at: usize,
    comment: Option<Span>,
    origin: Option<String>,
}

struct ImportSite {
    span: Span,
    module: Option<String>,
}

pub struct SourceQuery {
    scope: usize,
    offset: usize,
    pub module: Option<String>,
    pub qualified: bool,
}

impl Scope {
    fn new(parent: usize, indent: usize, span: Span, class: bool) -> Self {
        Self {
            parent,
            indent,
            span,
            class,
            names: HashMap::new(),
            redirects: HashMap::new(),
        }
    }
}

impl Binding {
    fn latest(&self, offset: usize) -> Option<&Definition> {
        if self.first.visible_at > offset {
            return None;
        }
        let count = self
            .reassignments
            .partition_point(|definition| definition.visible_at <= offset);
        Some(if count == 0 {
            &self.first
        } else {
            &self.reassignments[count - 1]
        })
    }
}

impl SourceIndex {
    pub fn parse(source: String) -> Self {
        let end = source.len() + 1;
        let mut lines = vec![0];
        lines.extend(source.match_indices('\n').map(|(offset, _)| offset + 1));
        let mut scopes = vec![Scope::new(0, 0, 0..end, false)];
        let mut imports = Vec::new();
        let mut current = 0;
        let mut tokens = Vec::new();
        let mut lexer = Lexer {
            source: source.as_bytes(),
            next: 0,
            line_start: 0,
            after_separator: false,
        };

        while let Some(statement) = lexer.statement(&mut tokens) {
            let offset = tokens[0].span.start;
            while current != 0
                && !statement.after_separator
                && statement.indent <= scopes[current].indent
            {
                scopes[current].span.end = offset;
                current = scopes[current].parent;
            }
            let (head, start) = statement_head(&source, &tokens);
            if matches!(head, "def" | "class") {
                if let Some(name) = tokens.get(start).filter(|token| token.name) {
                    record(
                        &mut scopes,
                        current,
                        name.text(&source),
                        statement.end,
                        None,
                        None,
                    );
                    if let Some(colon) = find_top(&source, &tokens[start..], ":").map(|i| i + start)
                    {
                        let child = scopes.len();
                        scopes.push(Scope::new(
                            current,
                            statement.indent,
                            tokens[colon].span.end..end,
                            head == "class",
                        ));
                        if head == "def" {
                            parameters(&source, &tokens[start + 1..colon], &mut scopes, child);
                        }
                        current = child;
                        if colon + 1 < tokens.len() {
                            index_statement(
                                &source,
                                &tokens[colon + 1..],
                                statement,
                                &mut scopes,
                                current,
                                &mut imports,
                            );
                        }
                    }
                }
                continue;
            }
            index_statement(
                &source,
                &tokens,
                statement,
                &mut scopes,
                current,
                &mut imports,
            );
        }

        Self {
            source,
            lines,
            scopes,
            imports,
        }
    }

    pub fn query(&self, line: usize, character: usize) -> SourceQuery {
        let start = self.lines.get(line).copied().unwrap_or(self.source.len());
        let end = self
            .lines
            .get(line + 1)
            .copied()
            .unwrap_or(self.source.len());
        let mut offset = start;
        let mut column = 0;
        for ch in self.source[start..end].chars() {
            if ch == '\n' || ch == '\r' || column + ch.len_utf16() > character {
                break;
            }
            column += ch.len_utf16();
            offset += ch.len_utf8();
        }
        let count = self
            .scopes
            .partition_point(|scope| scope.span.start <= offset);
        let mut scope = count.saturating_sub(1);
        while scope != 0 && offset >= self.scopes[scope].span.end {
            scope = self.scopes[scope].parent;
        }

        let count = self
            .imports
            .partition_point(|site| site.span.start <= offset);
        let site = count
            .checked_sub(1)
            .and_then(|i| self.imports.get(i))
            .filter(|site| offset <= site.span.end);
        if let Some(module) = site.and_then(|site| site.module.as_ref()) {
            return SourceQuery {
                scope,
                offset,
                module: (!module.is_empty()).then(|| module.clone()),
                qualified: true,
            };
        }
        let receiver = receiver_before(&self.source[start..offset]);
        let module = receiver
            .as_deref()
            .filter(|name| !name.is_empty())
            .and_then(|name| {
                resolve_path(&self.scopes, scope, name, offset).or_else(|| {
                    site.filter(|site| site.module.is_none())
                        .map(|_| name.to_owned())
                })
            });
        SourceQuery {
            scope,
            offset,
            module,
            qualified: receiver.is_some(),
        }
    }

    pub fn comment(&self, query: &SourceQuery, name: &str) -> Option<&str> {
        let binding = find_binding(&self.scopes, query.scope, name, query.offset)?;
        let comment = self.source.get(binding.first.comment.clone()?)?.trim();
        (!comment.is_empty()).then_some(comment)
    }

    pub fn origin(&self, query: &SourceQuery, name: &str) -> Option<&str> {
        find_binding(&self.scopes, query.scope, name, query.offset)?
            .latest(query.offset)?
            .origin
            .as_deref()
    }

    pub fn is_bound(&self, query: &SourceQuery, name: &str) -> bool {
        find_binding(&self.scopes, query.scope, name, query.offset).is_some()
    }
}

fn find_binding<'a>(
    scopes: &'a [Scope],
    mut scope: usize,
    name: &str,
    offset: usize,
) -> Option<&'a Binding> {
    loop {
        let here = &scopes[scope];
        if let Some(&target) = here.redirects.get(name) {
            return scopes[target]
                .names
                .get(name)
                .filter(|binding| binding.latest(offset).is_some());
        }
        if let Some(binding) = here.names.get(name) {
            if binding.latest(offset).is_some() {
                return Some(binding);
            }
            // A future local assignment still makes this a local name in a function.
            if scope != 0 && !here.class {
                return None;
            }
        }
        if scope == 0 {
            return None;
        }
        scope = here.parent;
        while scopes[scope].class {
            scope = scopes[scope].parent;
        }
    }
}

fn record(
    scopes: &mut [Scope],
    scope: usize,
    name: &str,
    visible_at: usize,
    comment: Option<Span>,
    origin: Option<String>,
) {
    let target = scopes[scope].redirects.get(name).copied().unwrap_or(scope);
    let definition = Definition {
        visible_at,
        comment,
        origin,
    };
    if let Some(binding) = scopes[target].names.get_mut(name) {
        binding.reassignments.push(Definition {
            comment: None,
            ..definition
        });
    } else {
        scopes[target].names.insert(
            name.to_owned(),
            Binding {
                first: definition,
                reassignments: Vec::new(),
            },
        );
    }
}

fn resolve_path(scopes: &[Scope], scope: usize, name: &str, offset: usize) -> Option<String> {
    let (root, suffix) = name.split_once('.').unwrap_or((name, ""));
    let origin = find_binding(scopes, scope, root, offset)?
        .latest(offset)?
        .origin
        .as_deref()?;
    Some(qualified(origin, suffix))
}

fn qualified(module: &str, member: &str) -> String {
    let mut path = String::with_capacity(module.len() + member.len() + 1);
    path.push_str(module);
    if !member.is_empty() {
        path.push('.');
        path.push_str(member);
    }
    path
}

#[derive(Clone)]
struct Token {
    span: Span,
    name: bool,
}

impl Token {
    fn text<'a>(&self, source: &'a str) -> &'a str {
        &source[self.span.clone()]
    }
}

struct Statement {
    indent: usize,
    end: usize,
    comment: Option<Span>,
    after_separator: bool,
}

struct Lexer<'a> {
    source: &'a [u8],
    next: usize,
    line_start: usize,
    after_separator: bool,
}

impl Lexer<'_> {
    fn statement(&mut self, tokens: &mut Vec<Token>) -> Option<Statement> {
        tokens.clear();
        let mut comment = None;
        let mut after_separator = self.after_separator;
        let mut indent = 0;
        let mut depth = 0usize;
        let mut first_line = 0;
        while let Some(&byte) = self.source.get(self.next) {
            let start = self.next;
            self.next += 1;
            match byte {
                b' ' | b'\t' | 0x0c => continue,
                b'\r' | b'\n' => {
                    if byte == b'\r' && self.source.get(self.next) == Some(&b'\n') {
                        self.next += 1;
                    }
                    self.line_start = self.next;
                    if depth == 0 && !tokens.is_empty() {
                        self.after_separator = false;
                        return Some(Statement {
                            indent,
                            end: start,
                            comment,
                            after_separator,
                        });
                    }
                    if tokens.is_empty() {
                        after_separator = false;
                    }
                    continue;
                }
                b'\\' if matches!(self.source.get(self.next), Some(b'\r' | b'\n')) => {
                    if self.source.get(self.next..self.next + 2) == Some(b"\r\n") {
                        self.next += 1;
                    }
                    self.next += 1;
                    self.line_start = self.next;
                    continue;
                }
                b'#' => {
                    while self
                        .source
                        .get(self.next)
                        .is_some_and(|b| !matches!(b, b'\r' | b'\n'))
                    {
                        self.next += 1;
                    }
                    if comment.is_none()
                        && tokens
                            .last()
                            .is_some_and(|token| token.span.end > self.line_start)
                        && (depth == 0 || first_line == self.line_start)
                    {
                        comment = Some(start + 1..self.next);
                    }
                    continue;
                }
                b';' if depth == 0 => {
                    if !tokens.is_empty() {
                        self.after_separator = true;
                        return Some(Statement {
                            indent,
                            end: start,
                            comment,
                            after_separator,
                        });
                    }
                    continue;
                }
                _ => {}
            }
            if tokens.is_empty() {
                indent = indentation(&self.source[self.line_start..start]);
                first_line = self.line_start;
            }
            let name = ident_start(byte);
            if name || byte.is_ascii_digit() {
                while self.source.get(self.next).is_some_and(|b| ident_byte(*b)) {
                    self.next += 1;
                }
            } else if matches!(byte, b'\'' | b'"') {
                self.string(byte);
            } else {
                if matches!(byte, b'(' | b'[' | b'{') {
                    depth += 1;
                } else if matches!(byte, b')' | b']' | b'}') {
                    depth = depth.saturating_sub(1);
                }
                if b":=!<>+-*/%&|^@".contains(&byte) && self.source.get(self.next) == Some(&b'=') {
                    self.next += 1;
                } else if b"<>*/".contains(&byte) && self.source.get(self.next) == Some(&byte) {
                    self.next += 1;
                    if self.source.get(self.next) == Some(&b'=') {
                        self.next += 1;
                    }
                }
            }
            tokens.push(Token {
                span: start..self.next,
                name,
            });
        }
        (!tokens.is_empty()).then_some(Statement {
            indent,
            end: self.next,
            comment,
            after_separator,
        })
    }

    fn string(&mut self, quote: u8) {
        let triple = self.source.get(self.next..self.next + 2) == Some(&[quote, quote]);
        if triple {
            self.next += 2;
        }
        while let Some(&byte) = self.source.get(self.next) {
            if !triple && matches!(byte, b'\r' | b'\n') {
                return;
            }
            self.next += 1;
            if byte == b'\\' {
                if self.source.get(self.next) == Some(&b'\r')
                    && self.source.get(self.next + 1) == Some(&b'\n')
                {
                    self.next += 1;
                }
                if let Some(&escaped) = self.source.get(self.next) {
                    self.next += 1;
                    if matches!(escaped, b'\r' | b'\n') {
                        self.line_start = self.next;
                    }
                }
            } else if byte == quote {
                if !triple {
                    return;
                }
                if self.source.get(self.next..self.next + 2) == Some(&[quote, quote]) {
                    self.next += 2;
                    return;
                }
            } else if byte == b'\n' || (byte == b'\r' && self.source.get(self.next) != Some(&b'\n'))
            {
                self.line_start = self.next;
            }
        }
    }
}

fn indentation(bytes: &[u8]) -> usize {
    let mut width = 0;
    for &byte in bytes {
        match byte {
            b' ' => width += 1,
            b'\t' => width = (width + 8) & !7,
            0x0c => width = 0,
            _ => break,
        }
    }
    width
}

fn ident_start(byte: u8) -> bool {
    byte == b'_' || byte.is_ascii_alphabetic() || byte >= 0x80
}

fn ident_byte(byte: u8) -> bool {
    ident_start(byte) || byte.is_ascii_digit()
}

fn receiver_before(line: &str) -> Option<Cow<'_, str>> {
    let bytes = line.as_bytes();
    let mut end = bytes.len();
    while end > 0 && ident_byte(bytes[end - 1]) {
        end -= 1;
    }
    while end > 0 && bytes[end - 1].is_ascii_whitespace() {
        end -= 1;
    }
    if bytes.get(end.checked_sub(1)?) != Some(&b'.') {
        return None;
    }
    let read_end = |end| {
        bytes[..end]
            .iter()
            .rposition(|b| !matches!(b, b' ' | b'\t'))
            .map_or(0, |i| i + 1)
    };
    let end = read_end(end - 1);
    let mut start = end;
    loop {
        while start > 0 && ident_byte(bytes[start - 1]) {
            start -= 1;
        }
        let dot = read_end(start);
        if dot == 0 || bytes[dot - 1] != b'.' || start == end {
            break;
        }
        let previous = read_end(dot - 1);
        if previous == 0 || !ident_byte(bytes[previous - 1]) {
            break;
        }
        start = previous;
    }
    let name = &line[start..end];
    // Keep member access distinct even when the owner is an expression such as a call.
    Some(if name.bytes().any(|byte| matches!(byte, b' ' | b'\t')) {
        Cow::Owned(name.split('.').map(str::trim).collect::<Vec<_>>().join("."))
    } else {
        Cow::Borrowed(name)
    })
}

fn statement_head<'a>(source: &'a str, tokens: &[Token]) -> (&'a str, usize) {
    let mut head = tokens[0].text(source);
    let mut start = 1;
    if head == "async" && tokens.len() >= 2 {
        head = tokens[1].text(source);
        start += 1;
    }
    (head, start)
}

fn top<'a>(source: &'a str, tokens: &'a [Token]) -> impl Iterator<Item = (usize, &'a str)> {
    let mut depth = 0usize;
    tokens.iter().enumerate().filter_map(move |(i, token)| {
        let name = token.text(source);
        let outer = depth == 0;
        match name {
            "(" | "[" | "{" => depth += 1,
            ")" | "]" | "}" => depth = depth.saturating_sub(1),
            _ => {}
        }
        outer.then_some((i, name))
    })
}

fn find_top(source: &str, tokens: &[Token], expected: &str) -> Option<usize> {
    top(source, tokens).find_map(|(i, value)| (value == expected).then_some(i))
}

fn parts<'a>(source: &'a str, tokens: &'a [Token]) -> impl Iterator<Item = &'a [Token]> {
    let mut start = 0;
    top(source, tokens)
        .filter_map(|(i, text)| (text == ",").then_some(i))
        .chain(std::iter::once(tokens.len()))
        .map(move |end| {
            let part = &tokens[start..end];
            start = end + 1;
            part
        })
}

fn delimited(source: &str, tokens: &[Token]) -> Option<usize> {
    if !matches!(tokens.first()?.text(source), "(" | "[" | "{") {
        return None;
    }
    let mut depth = 0usize;
    for (i, token) in tokens.iter().enumerate() {
        match token.text(source) {
            "(" | "[" | "{" => depth += 1,
            ")" | "]" | "}" => {
                depth -= 1;
                if depth == 0 {
                    return Some(i);
                }
            }
            _ => {}
        }
    }
    None
}

fn unwrap_parens<'a>(source: &str, tokens: &'a [Token]) -> &'a [Token] {
    if tokens
        .first()
        .is_some_and(|token| token.text(source) == "(")
        && delimited(source, tokens) == Some(tokens.len() - 1)
    {
        &tokens[1..tokens.len() - 1]
    } else {
        tokens
    }
}

fn parameters(source: &str, tokens: &[Token], scopes: &mut [Scope], scope: usize) {
    let Some(open) = top(source, tokens).find_map(|(i, token)| (token == "(").then_some(i)) else {
        return;
    };
    let tokens = &tokens[open..];
    let Some(close) = delimited(source, tokens) else {
        return;
    };
    let offset = scopes[scope].span.start;
    for parameter in parts(source, &tokens[1..close]) {
        let name = parameter
            .iter()
            .find(|token| !matches!(token.text(source), "*" | "**"));
        if let Some(name) = name.filter(|token| token.name) {
            record(scopes, scope, name.text(source), offset, None, None);
        }
    }
}

fn target_names(source: &str, mut tokens: &[Token], level: usize, add: &mut impl FnMut(&str)) {
    if tokens.is_empty() || level == 24 {
        return;
    }
    if tokens[0].text(source) == "*" {
        tokens = &tokens[1..];
    }
    if let [token] = tokens {
        if token.name {
            add(token.text(source));
        }
        return;
    }
    if matches!(tokens.first().map(|t| t.text(source)), Some("(" | "["))
        && delimited(source, tokens) == Some(tokens.len() - 1)
    {
        target_names(source, &tokens[1..tokens.len() - 1], level + 1, add);
    } else if find_top(source, tokens, ",").is_some() {
        for target in parts(source, tokens) {
            target_names(source, target, level + 1, add);
        }
    }
}

fn read_path(source: &str, tokens: &[Token]) -> (String, usize) {
    let mut path = String::new();
    let mut consumed = 0;
    for (i, token) in tokens.iter().enumerate() {
        let text = token.text(source);
        if i % 2 == 0 && token.name {
            if i != 0 {
                path.push('.');
            }
            path.push_str(text);
            consumed = i + 1;
        } else if i % 2 == 0 || text != "." {
            break;
        }
    }
    (path, consumed)
}

fn import_names(
    source: &str,
    tokens: &[Token],
    statement: Statement,
    scopes: &mut [Scope],
    scope: usize,
    sites: &mut Vec<ImportSite>,
) {
    let from = tokens[0].text(source) == "from";
    let (module, names, site_start) = if from {
        let start = 1 + tokens[1..]
            .iter()
            .take_while(|token| token.text(source) == ".")
            .count();
        let (module, length) = read_path(source, &tokens[start..]);
        let relative = start != 1;
        let end = if relative
            && tokens
                .get(start)
                .is_some_and(|token| token.text(source) == "import")
        {
            start
        } else {
            start + length
        };
        let Some(keyword) = tokens
            .get(end)
            .filter(|token| token.text(source) == "import")
        else {
            return;
        };
        if length == 0 && !relative {
            return;
        }
        (
            Some(if relative { String::new() } else { module }),
            &tokens[end + 1..],
            keyword.span.end,
        )
    } else {
        (None, &tokens[1..], tokens[0].span.end)
    };
    let names = if names.first().is_some_and(|token| token.text(source) == "(") {
        &names[1..delimited(source, names).unwrap_or(names.len())]
    } else {
        names
    };
    for part in parts(source, names) {
        if part.is_empty() {
            continue;
        }
        let (name, length) = read_path(source, part);
        if length == 0 {
            continue;
        }
        let alias = part
            .get(length)
            .filter(|token| token.text(source) == "as")
            .and_then(|_| part.get(length + 1))
            .filter(|token| token.name)
            .map(|token| token.text(source));
        let root = name.split('.').next().unwrap_or_default();
        let origin = match &module {
            Some(module) if module.is_empty() => None,
            Some(module) => Some(qualified(module, &name)),
            None if alias.is_some() => Some(name.clone()),
            None => Some(root.to_owned()),
        };
        record(
            scopes,
            scope,
            alias.unwrap_or(root),
            statement.end,
            statement.comment.clone(),
            origin,
        );
    }
    sites.push(ImportSite {
        span: site_start..statement.end,
        module,
    });
}

fn return_type(path: &str) -> Option<&str> {
    match path {
        "numpy.array" | "numpy.asarray" | "numpy.arange" | "numpy.zeros" | "numpy.ones"
        | "numpy.empty" | "numpy.linspace" => Some("numpy.ndarray"),
        "numpy.random.default_rng" => Some("numpy.random.Generator"),
        "pandas.read_csv" | "pandas.read_table" | "pandas.read_json" => Some("pandas.DataFrame"),
        "requests.get" | "requests.post" | "requests.put" | "requests.delete"
        | "requests.request" => Some("requests.Response"),
        "httpx.get" | "httpx.post" | "httpx.put" | "httpx.delete" | "httpx.request" => {
            Some("httpx.Response")
        }
        "re.compile" => Some("re.Pattern"),
        "datetime.datetime.now"
        | "datetime.datetime.strptime"
        | "datetime.datetime.fromisoformat" => Some("datetime.datetime"),
        "datetime.date.today" | "datetime.date.fromisoformat" => Some("datetime.date"),
        "pathlib.Path"
        | "pandas.DataFrame"
        | "pandas.Series"
        | "requests.Session"
        | "httpx.Client"
        | "httpx.AsyncClient"
        | "datetime.date"
        | "datetime.datetime"
        | "datetime.timedelta"
        | "collections.Counter"
        | "collections.deque" => Some(path),
        _ => None,
    }
}

fn assigned_origin(
    source: &str,
    tokens: &[Token],
    scopes: &[Scope],
    scope: usize,
    offset: usize,
) -> Option<String> {
    let tokens = unwrap_parens(source, tokens);
    let (name, length) = read_path(source, tokens);
    if length == 0 {
        return None;
    }
    let mut path = resolve_path(scopes, scope, &name, offset)?;
    if length < tokens.len() {
        if tokens[length].text(source) != "("
            || delimited(source, &tokens[length..]) != Some(tokens.len() - length - 1)
        {
            return None;
        }
        if let Some(kind) = return_type(&path) {
            if kind != path {
                path = kind.to_owned();
            }
        } else if !crate::imported_library::is_class(&path) {
            return None;
        }
    }
    Some(path)
}

fn index_statement(
    source: &str,
    tokens: &[Token],
    statement: Statement,
    scopes: &mut [Scope],
    scope: usize,
    sites: &mut Vec<ImportSite>,
) {
    let mut tokens = tokens;
    loop {
        let (head, start) = statement_head(source, tokens);
        if matches!(head, "import" | "from") {
            import_names(source, tokens, statement, scopes, scope, sites);
            return;
        }
        if matches!(head, "global" | "nonlocal") {
            for token in tokens[start..].iter().filter(|token| token.name) {
                let name = token.text(source);
                let mut target = 0;
                if head == "nonlocal" {
                    let mut parent = scopes[scope].parent;
                    while parent != 0 {
                        if !scopes[parent].class
                            && (target == 0 || scopes[parent].names.contains_key(name))
                        {
                            target = parent;
                            if scopes[parent].names.contains_key(name) {
                                break;
                            }
                        }
                        parent = scopes[parent].parent;
                    }
                }
                scopes[scope].redirects.insert(name.to_owned(), target);
            }
            return;
        }
        let compound = matches!(
            head,
            "if" | "elif" | "else" | "for" | "while" | "with" | "try" | "except" | "finally"
        ) || matches!(head, "match" | "case")
            && tokens
                .get(start)
                .is_some_and(|token| !matches!(token.text(source), ":" | "="));
        let colon = compound
            .then(|| find_top(source, &tokens[start..], ":").map(|i| i + start))
            .flatten();
        let header = &tokens[..colon.unwrap_or(tokens.len())];
        let inline = colon.is_some_and(|i| i + 1 < tokens.len());
        let comment = if inline {
            None
        } else {
            statement.comment.clone()
        };
        let visible = if inline {
            tokens[colon.unwrap()].span.end
        } else {
            statement.end
        };
        if head == "for" {
            if let Some(separator) = find_top(source, &header[start..], "in") {
                target_names(source, &header[start..start + separator], 0, &mut |name| {
                    record(scopes, scope, name, visible, comment.clone(), None)
                });
            }
        } else if matches!(head, "with" | "except") {
            for binding in parts(source, unwrap_parens(source, &header[start..])) {
                if let Some(index) = find_top(source, binding, "as") {
                    target_names(source, &binding[index + 1..], 0, &mut |name| {
                        record(scopes, scope, name, visible, comment.clone(), None)
                    });
                }
            }
        }
        for pair in header
            .windows(2)
            .filter(|pair| pair[0].name && pair[1].text(source) == ":=")
        {
            record(
                scopes,
                scope,
                pair[0].text(source),
                visible,
                comment.clone(),
                None,
            );
        }
        if compound {
            if let Some(colon) = colon.filter(|i| i + 1 < tokens.len()) {
                tokens = &tokens[colon + 1..];
                continue;
            }
            return;
        }
        if matches!(
            head,
            "return" | "raise" | "yield" | "assert" | "lambda" | "del"
        ) {
            return;
        }
        let mut assignments = top(source, tokens)
            .take_while(|(_, value)| *value != "lambda")
            .filter(|(_, value)| {
                matches!(
                    *value,
                    "=" | "+="
                        | "-="
                        | "*="
                        | "/="
                        | "//="
                        | "**="
                        | "%="
                        | "@="
                        | "&="
                        | "|="
                        | "^="
                        | "<<="
                        | ">>="
                )
            });
        let first = assignments.next();
        let last = assignments.last().or(first);
        let annotation = find_top(
            source,
            &tokens[..first.map_or(tokens.len(), |(i, _)| i)],
            ":",
        );
        if first.is_none() && annotation != Some(1) {
            return;
        }
        let result = last.filter(|(_, op)| *op == "=").and_then(|(i, _)| {
            assigned_origin(
                source,
                &tokens[i + 1..],
                scopes,
                scope,
                tokens[0].span.start,
            )
        });
        let first_end = annotation.unwrap_or_else(|| first.unwrap().0);
        target_names(source, &tokens[..first_end], 0, &mut |name| {
            record(
                scopes,
                scope,
                name,
                visible,
                statement.comment.clone(),
                result.clone(),
            )
        });
        if let (Some((mut previous, "=")), Some((last, "="))) = (first, last) {
            for (i, operator) in top(source, tokens).take_while(|(i, _)| *i <= last) {
                if operator == "=" && i > previous {
                    target_names(source, &tokens[previous + 1..i], 0, &mut |name| {
                        record(
                            scopes,
                            scope,
                            name,
                            visible,
                            statement.comment.clone(),
                            result.clone(),
                        )
                    });
                    previous = i;
                }
            }
        }
        return;
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn query(index: &SourceIndex, line: usize) -> SourceQuery {
        let length = index
            .source
            .lines()
            .nth(line)
            .unwrap()
            .encode_utf16()
            .count();
        index.query(line, length)
    }

    #[test]
    fn first_binding_and_scope_control_the_comment() {
        let index = SourceIndex::parse(
            concat!(
                "count = 0  # 模块中的数量\r\n",
                "count = 1  # 后续赋值\r\n",
                "other = 0\r\n",
                "other = 1  # 不能当作首次定义\r\n",
                "def read():\r\n",
                "    count: int = 2  # 函数中的数量\r\n",
                "    cou\r\n",
                "def write(count):\r\n",
                "    cou\r\n",
                "cou\r\n",
            )
            .to_owned(),
        );
        assert_eq!(
            index.comment(&query(&index, 6), "count"),
            Some("函数中的数量")
        );
        assert_eq!(index.comment(&query(&index, 8), "count"), None);
        assert_eq!(
            index.comment(&query(&index, 9), "count"),
            Some("模块中的数量")
        );
        assert_eq!(index.comment(&query(&index, 9), "other"), None);
    }

    #[test]
    fn recognizes_bindings_and_leaves_strings_opaque() {
        let index = SourceIndex::parse(
            concat!(
                "'''\n",
                "count = 3 # 文档文本\n",
                "'''\n",
                "text = '# 井号在字符串中' # 真实说明\n",
                "left, (middle, right) = (1, (2, 3)) # 打包值\n",
                "with open('file') as source: # 输入文件\n",
                "    for line in source: # 当前行\n",
                "        value = (\n",
                "            line  # 表达式内的注释\n",
                "        ) # 接收的值\n",
                "         val\n",
            )
            .to_owned(),
        );
        let at = query(&index, 10);
        for (name, expected) in [
            ("text", "真实说明"),
            ("middle", "打包值"),
            ("source", "输入文件"),
            ("line", "当前行"),
            ("value", "接收的值"),
        ] {
            assert_eq!(index.comment(&at, name), Some(expected));
        }
        assert_eq!(index.comment(&at, "count"), None);
    }

    #[test]
    fn resolves_absolute_import_paths_and_reassignments() {
        let index = SourceIndex::parse(
            concat!(
                "import numpy as np\n",
                "from pathlib import Path as P\n",
                "file = P('模型.csv')\n",
                "file.read_te\n",
                "title = '😀'; np . linalg . nor\n",
                "from statistics import (\n",
                "    medi\n",
                ")\n",
                "np = '本地变量'\n",
                "np.spl\n",
                "from . import math as np\n",
                "np.sqr\n",
            )
            .to_owned(),
        );
        assert_eq!(query(&index, 3).module.as_deref(), Some("pathlib.Path"));
        assert_eq!(query(&index, 4).module.as_deref(), Some("numpy.linalg"));
        assert_eq!(query(&index, 6).module.as_deref(), Some("statistics"));
        assert_eq!(query(&index, 9).module, None);
        assert_eq!(query(&index, 11).module, None);
    }
}
