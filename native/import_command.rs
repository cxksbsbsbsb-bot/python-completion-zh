#![allow(unsafe_op_in_unsafe_fn)]

use std::ffi::c_void;
use std::path::{Component, PathBuf, Prefix};
use std::ptr::null_mut;

use crate::imported_library::{import_file, initialize, ImportSummary};

type Env = *mut c_void;
type Value = *mut c_void;
type Info = *mut c_void;
type Callback = unsafe extern "C" fn(Env, Info) -> Value;
type Key = &'static [u8];

unsafe extern "C" {
    static api_get_cb_info: unsafe extern "C" fn(
        Env, Info, *mut usize, *mut Value, *mut Value, *mut *mut c_void,
    ) -> i32;
    static api_get_undefined: unsafe extern "C" fn(Env, *mut Value) -> i32;
    static api_get_named_property: unsafe extern "C" fn(Env, Value, *const u8, *mut Value) -> i32;
    static api_set_named_property: unsafe extern "C" fn(Env, Value, *const u8, Value) -> i32;
    static api_create_object: unsafe extern "C" fn(Env, *mut Value) -> i32;
    static api_create_string_utf8: unsafe extern "C" fn(Env, *const u8, usize, *mut Value) -> i32;
    static api_get_value_string_utf8: unsafe extern "C" fn(
        Env, Value, *mut u8, usize, *mut usize,
    ) -> i32;
    static api_create_uint32: unsafe extern "C" fn(Env, u32, *mut Value) -> i32;
    static api_get_boolean: unsafe extern "C" fn(Env, bool, *mut Value) -> i32;
    static api_get_value_bool: unsafe extern "C" fn(Env, Value, *mut bool) -> i32;
    static api_typeof: unsafe extern "C" fn(Env, Value, *mut u32) -> i32;
    static api_create_array_with_length: unsafe extern "C" fn(Env, usize, *mut Value) -> i32;
    static api_set_element: unsafe extern "C" fn(Env, Value, u32, Value) -> i32;
    static api_get_array_length: unsafe extern "C" fn(Env, Value, *mut u32) -> i32;
    static api_get_element: unsafe extern "C" fn(Env, Value, u32, *mut Value) -> i32;
    static api_create_function: unsafe extern "C" fn(
        Env, *const u8, usize, Callback, *mut c_void, *mut Value,
    ) -> i32;
    static api_call_function: unsafe extern "C" fn(
        Env, Value, Value, usize, *const Value, *mut Value,
    ) -> i32;
    static api_get_and_clear_last_exception: unsafe extern "C" fn(Env, *mut Value) -> i32;
}

const COMMAND: &str = "pythonCompletionZh.importLibraryDocs";
const WINDOW: Key = b"window\0";
const STORAGE_PATH: Key = b"storagePath\0";
const STORAGE_READY: Key = b"storageReady\0";
const FILE_PATH: Key = b"fsPath\0";
const LOCAL_FILE_ERROR: &str = "请选择 Windows 本地的 .s 或 .inc 汇编数据文件.";
const STORAGE_ERROR: &str = "扩展的本地存储目录不可用.";

#[derive(Clone, Copy)]
struct Napi(Env);

impl Napi {
    unsafe fn output(self, call: impl FnOnce(*mut Value) -> i32) -> Option<Value> {
        let mut value = null_mut();
        (call(&mut value) == 0 && !value.is_null()).then_some(value)
    }

    unsafe fn undefined(self) -> Value {
        self.output(|out| api_get_undefined(self.0, out)).unwrap_or(null_mut())
    }

    unsafe fn clear_exception(self) {
        let mut ignored = null_mut();
        api_get_and_clear_last_exception(self.0, &mut ignored);
    }

    unsafe fn fallback(self, result: Option<Value>) -> Value {
        result.unwrap_or_else(|| {
            self.clear_exception();
            self.undefined()
        })
    }

    unsafe fn object(self) -> Option<Value> {
        self.output(|out| api_create_object(self.0, out))
    }

    unsafe fn string(self, text: &str) -> Option<Value> {
        self.output(|out| api_create_string_utf8(self.0, text.as_ptr(), text.len(), out))
    }

    unsafe fn read_string(self, value: Value) -> Option<String> {
        // Windows paths can contain up to 32,767 UTF-16 code units.
        const MAX_UTF8_BYTES: usize = 128 * 1024;
        let mut length = 0;
        if api_get_value_string_utf8(self.0, value, null_mut(), 0, &mut length) != 0
            || length > MAX_UTF8_BYTES
        {
            return None;
        }
        let mut bytes = vec![0; length + 1];
        let mut written = 0;
        if api_get_value_string_utf8(self.0, value, bytes.as_mut_ptr(), bytes.len(), &mut written) != 0
            || written != length
        {
            return None;
        }
        bytes.truncate(written);
        String::from_utf8(bytes).ok()
    }

    unsafe fn number(self, number: usize) -> Option<Value> {
        let number = u32::try_from(number).ok()?;
        self.output(|out| api_create_uint32(self.0, number, out))
    }

    unsafe fn boolean(self, value: bool) -> Option<Value> {
        self.output(|out| api_get_boolean(self.0, value, out))
    }

    unsafe fn is_true(self, value: Value) -> bool {
        let mut flag = false;
        api_get_value_bool(self.0, value, &mut flag) == 0 && flag
    }

    unsafe fn value_type(self, value: Value) -> Option<u32> {
        let mut value_type = 0;
        (api_typeof(self.0, value, &mut value_type) == 0).then_some(value_type)
    }

    unsafe fn get(self, value: Value, key: Key) -> Option<Value> {
        self.output(|out| api_get_named_property(self.0, value, key.as_ptr(), out))
    }

    unsafe fn set(self, object: Value, key: Key, value: Value) -> Option<()> {
        (api_set_named_property(self.0, object, key.as_ptr(), value) == 0).then_some(())
    }

    unsafe fn method(self, receiver: Value, key: Key, args: &[Value]) -> Option<Value> {
        let function = self.get(receiver, key)?;
        self.output(|out| api_call_function(self.0, receiver, function, args.len(), args.as_ptr(), out))
    }

    unsafe fn array(self, values: &[Value]) -> Option<Value> {
        let array = self.output(|out| api_create_array_with_length(self.0, values.len(), out))?;
        for (index, value) in values.iter().copied().enumerate() {
            if api_set_element(self.0, array, index as u32, value) != 0 {
                return None;
            }
        }
        Some(array)
    }

    unsafe fn length(self, array: Value) -> Option<u32> {
        let mut length = 0;
        (api_get_array_length(self.0, array, &mut length) == 0).then_some(length)
    }

    unsafe fn element(self, array: Value, index: u32) -> Option<Value> {
        self.output(|out| api_get_element(self.0, array, index, out))
    }

    unsafe fn callback(self, info: Info) -> Option<(Value, Value)> {
        let mut argc = 1;
        let mut argument = self.undefined();
        let mut receiver = null_mut();
        (api_get_cb_info(self.0, info, &mut argc, &mut argument, &mut receiver, null_mut()) == 0)
            .then_some((receiver, argument))
    }

    unsafe fn function(self, callback: Callback) -> Option<Value> {
        let name = b"pythonCompletionZhImportCallback";
        self.output(|out| api_create_function(self.0, name.as_ptr(), name.len(), callback, null_mut(), out))
    }

    // A bound JS function keeps the receiver alive across picker promises.
    unsafe fn bound(self, state: Value, callback: Callback) -> Option<Value> {
        self.method(self.function(callback)?, b"bind\0", &[state])
    }
}

fn local_absolute_path(path: String) -> Option<PathBuf> {
    if path.contains('\0') {
        return None;
    }
    let path = PathBuf::from(path);
    match path.components().next() {
        Some(Component::Prefix(prefix))
            if path.is_absolute() && matches!(prefix.kind(), Prefix::Disk(_) | Prefix::VerbatimDisk(_)) =>
        {
            Some(path)
        }
        _ => None,
    }
}

unsafe fn local_import_file(napi: Napi, uri: Value) -> Option<PathBuf> {
    const NAPI_OBJECT: u32 = 6;
    if napi.value_type(uri)? != NAPI_OBJECT
        || napi.read_string(napi.get(uri, b"scheme\0")?)? != "file"
    {
        return None;
    }
    let authority = napi.get(uri, b"authority\0")?;
    if !matches!(napi.value_type(authority)?, 0 | 1) && !napi.read_string(authority)?.is_empty() {
        return None;
    }
    let path = local_absolute_path(napi.read_string(napi.get(uri, FILE_PATH)?)?)?;
    let extension = path.extension()?.to_str()?;
    (extension.eq_ignore_ascii_case("s") || extension.eq_ignore_ascii_case("inc")).then_some(path)
}

unsafe extern "C" fn ignore_notification_error(env: Env, _: Info) -> Value {
    Napi(env).undefined()
}

unsafe fn notify(napi: Napi, state: Value, method: Key, text: &str) {
    let result = (|| {
        let window = napi.get(state, WINDOW)?;
        let notification = napi.method(window, method, &[napi.string(text)?])?;
        if napi.value_type(notification)? == 6 {
            napi.method(notification, b"catch\0", &[napi.function(ignore_notification_error)?])?;
        }
        Some(notification)
    })();
    napi.fallback(result);
}

unsafe fn show_error(napi: Napi, state: Value, text: &str) -> Value {
    napi.clear_exception();
    notify(napi, state, b"showErrorMessage\0", text);
    napi.undefined()
}

unsafe fn ensure_storage(napi: Napi, state: Value) -> Result<(), String> {
    if napi.get(state, STORAGE_READY).is_some_and(|ready| napi.is_true(ready)) {
        return Ok(());
    }
    let path = napi.get(state, STORAGE_PATH)
        .and_then(|value| napi.read_string(value))
        .and_then(local_absolute_path)
        .ok_or_else(|| STORAGE_ERROR.to_owned())?;
    initialize(&path)?;
    if let Some(ready) = napi.boolean(true) {
        napi.set(state, STORAGE_READY, ready);
    }
    Ok(())
}

unsafe fn summary_value(napi: Napi, summary: &ImportSummary) -> Option<Value> {
    let value = napi.object()?;
    napi.set(value, b"entries\0", napi.number(summary.entries)?)?;
    napi.set(value, b"libraries\0", napi.number(summary.libraries)?)?;
    Some(value)
}

unsafe fn run_import(napi: Napi, state: Value, uri: Value) -> Value {
    let Some(path) = local_import_file(napi, uri) else {
        return show_error(napi, state, LOCAL_FILE_ERROR);
    };
    match ensure_storage(napi, state).and_then(|()| import_file(&path)) {
        Ok(summary) => {
            let message = format!("已导入 {} 个库的 {} 条中文说明.", summary.libraries, summary.entries);
            notify(napi, state, b"showInformationMessage\0", &message);
            napi.fallback(summary_value(napi, &summary))
        }
        Err(error) => show_error(napi, state, &format!("导入中文库说明失败. {error}")),
    }
}

unsafe extern "C" fn picker_selected(env: Env, info: Info) -> Value {
    let napi = Napi(env);
    let Some((state, files)) = napi.callback(info) else {
        return napi.fallback(None);
    };
    match napi.value_type(files) {
        Some(0 | 1) => napi.undefined(),
        _ => match napi.length(files) {
            Some(0) => napi.undefined(),
            Some(1) => match napi.element(files, 0) {
                Some(uri) => run_import(napi, state, uri),
                None => show_error(napi, state, LOCAL_FILE_ERROR),
            },
            _ => show_error(napi, state, LOCAL_FILE_ERROR),
        },
    }
}

unsafe extern "C" fn picker_failed(env: Env, info: Info) -> Value {
    let napi = Napi(env);
    match napi.callback(info) {
        Some((state, _)) => show_error(napi, state, "无法打开文件选择器."),
        None => napi.fallback(None),
    }
}

unsafe fn pick_file(napi: Napi, state: Value) -> Option<Value> {
    let options = napi.object()?;
    let yes = napi.boolean(true)?;
    let no = napi.boolean(false)?;
    napi.set(options, b"canSelectFiles\0", yes)?;
    napi.set(options, b"canSelectFolders\0", no)?;
    napi.set(options, b"canSelectMany\0", no)?;
    napi.set(options, b"title\0", napi.string("选择中文库说明文件")?)?;
    let filters = napi.object()?;
    let extensions = napi.array(&[napi.string("s")?, napi.string("inc")?])?;
    napi.set(filters, "汇编数据\0".as_bytes(), extensions)?;
    napi.set(options, b"filters\0", filters)?;

    let selected = napi.bound(state, picker_selected)?;
    let failed = napi.bound(state, picker_failed)?;
    let window = napi.get(state, WINDOW)?;
    let picker = napi.method(window, b"showOpenDialog\0", &[options])?;
    napi.method(picker, b"then\0", &[selected, failed])
}

unsafe extern "C" fn import_library_docs(env: Env, info: Info) -> Value {
    let napi = Napi(env);
    let Some((state, uri)) = napi.callback(info) else {
        return napi.fallback(None);
    };
    if matches!(napi.value_type(uri), Some(0 | 1)) {
        pick_file(napi, state).unwrap_or_else(|| show_error(napi, state, "无法打开文件选择器."))
    } else {
        run_import(napi, state, uri)
    }
}

#[no_mangle]
pub unsafe extern "C" fn register_library_docs(env: Env, context: Value, vscode: Value) {
    let napi = Napi(env);
    let registered = (|| {
        let state = napi.object()?;
        napi.set(state, WINDOW, napi.get(vscode, WINDOW)?)?;

        let storage = napi.get(context, b"globalStorageUri\0")
            .and_then(|uri| napi.get(uri, FILE_PATH));
        if let Some(storage) = storage {
            napi.set(state, STORAGE_PATH, storage)?;
            // Retry only on a subsequent valid import if startup storage was inaccessible.
            let _ = ensure_storage(napi, state);
        } else {
            napi.clear_exception();
        }

        let commands = napi.get(vscode, b"commands\0")?;
        let id = napi.string(COMMAND)?;
        let callback = napi.bound(state, import_library_docs)?;
        let subscription = napi.method(commands, b"registerCommand\0", &[id, callback])?;
        let subscriptions = napi.get(context, b"subscriptions\0")?;
        napi.method(subscriptions, b"push\0", &[subscription])
    })();
    napi.fallback(registered);
}
