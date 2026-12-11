use core::cmp::Ordering;
use core::ptr;

core::arch::global_asm!(include_str!("library-data.s"));

#[repr(C)]
struct Scope {
    name: u32,
    documentation: u32,
    members: u32,
    member_count: u16,
    name_length: u16,
}

#[repr(C)]
struct Member {
    name: u32,
    documentation: u32,
    name_length: u16,
    kind: u8,
    reserved: u8,
}

unsafe extern "C" {
    static library_text_base: u8;
    static library_scopes: Scope;
    static library_scopes_end: u8;
}

// The assembler lays out names and records in one read-only PE section.
// Content references are offsets relative to that section's start.
unsafe fn text_at(offset: u32) -> *const u8 {
    core::ptr::addr_of!(library_text_base).wrapping_add(offset as usize)
}

unsafe fn compare(
    query: *const u8,
    query_length: usize,
    stored: *const u8,
    stored_length: usize,
) -> Ordering {
    for index in 0..query_length.min(stored_length) {
        let query_byte = unsafe { *query.add(index) };
        let stored_byte = unsafe { *stored.add(index) };
        match query_byte.cmp(&stored_byte) {
            Ordering::Equal => {}
            difference => return difference,
        }
    }
    query_length.cmp(&stored_length)
}

unsafe fn find_scope(module: *const u8, length: usize) -> Option<&'static Scope> {
    let table = core::ptr::addr_of!(library_scopes);
    let end = core::ptr::addr_of!(library_scopes_end) as usize;
    let mut first = 0;
    let mut last = (end - table as usize) / core::mem::size_of::<Scope>();
    while first < last {
        let index = first + (last - first) / 2;
        let scope = unsafe { &*table.wrapping_add(index) };
        match unsafe { compare(module, length, text_at(scope.name), scope.name_length as usize) } {
            Ordering::Less => last = index,
            Ordering::Greater => first = index + 1,
            Ordering::Equal => return Some(scope),
        }
    }
    None
}

unsafe fn find_member(scope: &Scope, name: *const u8, length: usize) -> Option<&Member> {
    let members = unsafe { text_at(scope.members).cast::<Member>() };
    let mut first = 0;
    let mut last = scope.member_count as usize;
    while first < last {
        let index = first + (last - first) / 2;
        let member = unsafe { &*members.add(index) };
        match unsafe { compare(name, length, text_at(member.name), member.name_length as usize) } {
            Ordering::Less => last = index,
            Ordering::Greater => first = index + 1,
            Ordering::Equal => return Some(member),
        }
    }
    None
}

pub fn library_doc_for_kind(module: &str, name: &str, kind: u32) -> *const u8 {
    if module.is_empty() || module.len() > 128 || name.len() > 128 {
        return ptr::null();
    }
    let Some(scope) = (unsafe { find_scope(module.as_ptr(), module.len()) }) else {
        return ptr::null();
    };
    if name.is_empty() {
        return if kind == 8 {
            unsafe { text_at(scope.documentation) }
        } else {
            ptr::null()
        };
    }
    let Some(member) = (unsafe { find_member(scope, name.as_ptr(), name.len()) }) else {
        return ptr::null();
    };
    // Pylance can represent a callable as Function or Method, and attributes
    // can appear as a field, variable, property, enum member or constant.
    let allowed = match member.kind {
        1 | 6 => matches!(kind, 1 | 2),
        2 => matches!(kind, 3 | 6),
        3 | 4 => matches!(kind, 4 | 5 | 9 | 19 | 20),
        5 => kind == 8,
        7 => matches!(kind, 1 | 2 | 4 | 5 | 9 | 20),
        _ => false,
    };
    if allowed {
        unsafe { text_at(member.documentation) }
    } else {
        ptr::null()
    }
}

// Accepts exact canonical Python scopes and members, case-sensitive.
// Empty member names select the scope summary. The return is an immutable,
// NUL-terminated UTF-8 string owned by the native module, or NULL on a miss.
//
// Non-empty inputs must point to at least the indicated number of bytes.
#[no_mangle]
pub unsafe extern "C" fn library_doc(
    module: *const u8,
    module_len: usize,
    name: *const u8,
    name_len: usize,
) -> *const u8 {
    if module.is_null() || module_len == 0 || module_len > 128
        || name_len > 128 || (name.is_null() && name_len != 0)
    {
        return ptr::null();
    }
    let Some(scope) = (unsafe { find_scope(module, module_len) }) else {
        return ptr::null();
    };
    if name_len == 0 {
        return unsafe { text_at(scope.documentation) };
    }
    match unsafe { find_member(scope, name, name_len) } {
        Some(member) => unsafe { text_at(member.documentation) },
        None => ptr::null(),
    }
}
