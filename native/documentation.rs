mod cloud;
mod editor;
mod import_command;
mod imported_library;
mod library;
mod python_source;

use core::slice;

// Called with a bounded, readable UTF-8 buffer from Node-API. Code and
// Markdown fences are excluded from the prose language decision.
#[no_mangle]
pub unsafe extern "C" fn python_completion_chinese_documentation(
    bytes: *const u8,
    length: usize,
) -> bool {
    if bytes.is_null() || length == 0 || length > 4095 {
        return false;
    }
    let text = unsafe { slice::from_raw_parts(bytes, length) };
    let mut index = 0;
    let mut fence = false;
    let mut inline = false;
    let mut han = false;
    let mut word_length = 0;
    let mut preceding_word = false;
    let mut english_words = false;

    while let Some(&byte) = text.get(index) {
        if byte == b'`' {
            if text.get(index + 1) == Some(&b'`') && text.get(index + 2) == Some(&b'`') {
                fence = !fence;
                inline = false;
                index += 3;
            } else {
                inline = !inline;
                index += 1;
            }
            preceding_word = false;
            word_length = 0;
            continue;
        }
        if fence || inline {
            index += 1;
            continue;
        }
        if byte.is_ascii_alphabetic() {
            word_length += 1;
            index += 1;
            continue;
        }
        if word_length >= 2 {
            english_words |= preceding_word;
            preceding_word = true;
        }
        word_length = 0;
        if !byte.is_ascii_whitespace() && !byte.is_ascii_punctuation() {
            preceding_word = false;
        }

        if byte >= 0xe0 {
            let next = u32::from(*text.get(index + 1).unwrap_or(&0) & 0x3f);
            let tail = u32::from(*text.get(index + 2).unwrap_or(&0) & 0x3f);
            let code = if byte < 0xf0 {
                (u32::from(byte & 0x0f) << 12) | (next << 6) | tail
            } else {
                let last = u32::from(*text.get(index + 3).unwrap_or(&0) & 0x3f);
                (u32::from(byte & 7) << 18) | (next << 12) | (tail << 6) | last
            };
            han |= matches!(code, 0x3400..=0x9fff | 0xf900..=0xfaff | 0x20000..=0x323af);
        }
        index += 1;
    }

    english_words |= word_length >= 2 && preceding_word;
    han && !english_words
}

// Pylance's detail is normally "Auto-import". Other completion providers
// may expose the concrete Python import statement in the same field.
#[no_mangle]
pub unsafe extern "C" fn python_completion_is_import_detail(
    bytes: *const u8,
    length: usize,
) -> bool {
    if bytes.is_null() || length > 255 {
        return false;
    }
    let text = unsafe { slice::from_raw_parts(bytes, length) };
    let mut cursor = text.iter().copied().skip_while(u8::is_ascii_whitespace);
    let Some(first) = cursor.next() else {
        return false;
    };
    match first.to_ascii_lowercase() {
        b'a' => {
            if !starts_ascii(&mut cursor, b"uto") {
                return false;
            }
            match cursor.next() {
                Some(b'-' | b' ') => starts_ascii(&mut cursor, b"import"),
                Some(b'i' | b'I') => starts_ascii(&mut cursor, b"mport"),
                _ => false,
            }
        }
        b'f' => starts_ascii(&mut cursor, b"rom "),
        b'i' => starts_ascii(&mut cursor, b"mport "),
        _ => false,
    }
}

fn starts_ascii(iterator: &mut impl Iterator<Item = u8>, prefix: &[u8]) -> bool {
    prefix
        .iter()
        .all(|&expected| iterator.next().is_some_and(|byte| byte.eq_ignore_ascii_case(&expected)))
}

// Return the English prose range packed as (end << 16) | start. A leading
// provider code fence contains the signature and need not be sent to Copilot.
#[no_mangle]
pub unsafe extern "C" fn python_completion_english_prose(
    bytes: *const u8,
    length: usize,
) -> u32 {
    if bytes.is_null() || length == 0 || length > 4095 {
        return 0;
    }
    let text = unsafe { slice::from_raw_parts(bytes, length) };
    let mut start = 0;
    let mut end = length;
    while text.get(start).is_some_and(u8::is_ascii_whitespace) {
        start += 1;
    }
    if text.get(start..start + 3) == Some(b"```") {
        start += 3;
        let mut closed = false;
        while start < end {
            if text.get(start..start + 4) == Some(b"\n```") {
                start += 4;
                closed = true;
                break;
            }
            start += 1;
        }
        if !closed {
            return 0;
        }
    }
    while text.get(start).is_some_and(u8::is_ascii_whitespace) {
        start += 1;
    }
    if text.get(start..start + 3) == Some(b"---") {
        start += 3;
        while text.get(start).is_some_and(u8::is_ascii_whitespace) {
            start += 1;
        }
    }
    while end > start && text.get(end - 1).is_some_and(u8::is_ascii_whitespace) {
        end -= 1;
    }
    let Some(prose) = text.get(start..end) else {
        return 0;
    };
    let mut word_length = 0;
    let mut words = 0;
    let mut inline = false;
    for &byte in prose {
        if byte == b'`' {
            inline = !inline;
        }
        if !inline && byte.is_ascii_alphabetic() {
            word_length += 1;
        } else {
            words += if word_length >= 2 { 1 } else { 0 };
            word_length = 0;
        }
    }
    words += if word_length >= 2 { 1 } else { 0 };
    if words < 2 {
        return 0;
    }
    ((end as u32) << 16) | (start as u32)
}
