#![allow(unsafe_op_in_unsafe_fn)]

use core::ffi::c_void;
use core::mem::MaybeUninit;
use core::ptr::{addr_of, null_mut};
use core::sync::atomic::{AtomicPtr, Ordering};

core::arch::global_asm!(include_str!("cloud_strings.s"));

type Value = *mut c_void;
type Env = *mut c_void;
type Info = *mut c_void;
type Reference = *mut c_void;
type Callback = unsafe extern "C" fn(Env, Info) -> Value;
type Key = *const u8;

unsafe extern "C" {
    static vscode_ref: Reference;
    static api_get_cb_info: unsafe extern "C" fn(Env, Info, *mut usize, *mut Value, *mut Value, *mut *mut c_void) -> i32;
    static api_get_global: unsafe extern "C" fn(Env, *mut Value) -> i32;
    static api_get_undefined: unsafe extern "C" fn(Env, *mut Value) -> i32;
    static api_create_object: unsafe extern "C" fn(Env, *mut Value) -> i32;
    static api_create_string_utf8: unsafe extern "C" fn(Env, Key, usize, *mut Value) -> i32;
    static api_create_uint32: unsafe extern "C" fn(Env, u32, *mut Value) -> i32;
    static api_get_boolean: unsafe extern "C" fn(Env, bool, *mut Value) -> i32;
    static api_get_value_bool: unsafe extern "C" fn(Env, Value, *mut bool) -> i32;
    static api_get_value_uint32: unsafe extern "C" fn(Env, Value, *mut u32) -> i32;
    static api_get_value_string_utf8: unsafe extern "C" fn(Env, Value, *mut u8, usize, *mut usize) -> i32;
    static api_typeof: unsafe extern "C" fn(Env, Value, *mut u32) -> i32;
    static api_get_named_property: unsafe extern "C" fn(Env, Value, Key, *mut Value) -> i32;
    static api_set_named_property: unsafe extern "C" fn(Env, Value, Key, Value) -> i32;
    static api_create_function: unsafe extern "C" fn(Env, Key, usize, Callback, *mut c_void, *mut Value) -> i32;
    static api_call_function: unsafe extern "C" fn(Env, Value, Value, usize, *const Value, *mut Value) -> i32;
    static api_new_instance: unsafe extern "C" fn(Env, Value, usize, *const Value, *mut Value) -> i32;
    static api_create_array_with_length: unsafe extern "C" fn(Env, usize, *mut Value) -> i32;
    static api_get_array_length: unsafe extern "C" fn(Env, Value, *mut u32) -> i32;
    static api_get_element: unsafe extern "C" fn(Env, Value, u32, *mut Value) -> i32;
    static api_set_element: unsafe extern "C" fn(Env, Value, u32, Value) -> i32;
    static api_create_reference: unsafe extern "C" fn(Env, Value, u32, *mut Reference) -> i32;
    static api_delete_reference: unsafe extern "C" fn(Env, Reference) -> i32;
    static api_get_reference_value: unsafe extern "C" fn(Env, Reference, *mut Value) -> i32;
    static api_get_and_clear_last_exception: unsafe extern "C" fn(Env, *mut Value) -> i32;
}

macro_rules! literal_symbols {
    ($($name:ident),* $(,)?) => {
        unsafe extern "C" { $(static $name: u8;)* }
    };
}

literal_symbols!(
    cl_context, cl_vscode, cl_sample_enabled, cl_model, cl_target, cl_token,
    cl_source, cl_timer, cl_listener, cl_resolve, cl_done, cl_language_access,
    cl_can_send, cl_commands, cl_register, cl_command, cl_subscriptions, cl_push,
    cl_global_state, cl_opt_in, cl_get, cl_update, cl_lm, cl_select, cl_vendor,
    cl_copilot, cl_sample, cl_message, cl_user, cl_send, cl_callback, cl_bind,
    cl_then, cl_catch, cl_window, cl_info, cl_warning, cl_enabled_text,
    cl_failed_text, cl_cancelled, cl_on_cancel, cl_cancel, cl_dispose,
    cl_cancel_source, cl_set_timeout, cl_clear_timeout, cl_promise, cl_race,
    cl_json, cl_stringify, cl_concat, cl_prompt, cl_text, cl_array, cl_from_async,
    cl_join, cl_empty, cl_trim, cl_markdown, cl_append_text, cl_documentation,
    cl_microtask, cl_map, cl_cache, cl_raw, cl_size, cl_set, cl_clear,
);

macro_rules! key {
    ($name:ident) => { addr_of!($name) };
}

#[unsafe(no_mangle)]
static cloud_model_ref: AtomicPtr<c_void> = AtomicPtr::new(null_mut());
static mut CONTEXT_REF: Reference = null_mut();
static mut TRANSLATIONS_REF: Reference = null_mut();

#[derive(Clone, Copy)]
struct Napi(Env);

impl Napi {
    unsafe fn output(self, f: impl FnOnce(*mut Value) -> i32) -> Option<Value> {
        let mut value = null_mut();
        (f(&mut value) == 0 && !value.is_null()).then_some(value)
    }

    unsafe fn global(self) -> Option<Value> {
        self.output(|out| api_get_global(self.0, out))
    }

    unsafe fn undefined(self) -> Value {
        self.output(|out| api_get_undefined(self.0, out)).unwrap_or(null_mut())
    }

    unsafe fn clear(self) {
        let mut ignored = null_mut();
        api_get_and_clear_last_exception(self.0, &mut ignored);
    }

    unsafe fn best(self, result: Option<Value>, fallback: Value) -> Value {
        result.unwrap_or_else(|| {
            self.clear();
            fallback
        })
    }

    unsafe fn object(self) -> Option<Value> {
        self.output(|out| api_create_object(self.0, out))
    }

    unsafe fn string(self, value: Key) -> Option<Value> {
        self.output(|out| api_create_string_utf8(self.0, value, usize::MAX, out))
    }

    unsafe fn number(self, value: u32) -> Option<Value> {
        self.output(|out| api_create_uint32(self.0, value, out))
    }

    unsafe fn boolean(self, value: bool) -> Option<Value> {
        self.output(|out| api_get_boolean(self.0, value, out))
    }

    unsafe fn is_true(self, value: Value) -> bool {
        let mut result = false;
        api_get_value_bool(self.0, value, &mut result) == 0 && result
    }

    unsafe fn integer(self, value: Value) -> Option<u32> {
        let mut result = 0;
        (api_get_value_uint32(self.0, value, &mut result) == 0).then_some(result)
    }

    unsafe fn is_present(self, value: Value) -> bool {
        let mut value_type = 0;
        api_typeof(self.0, value, &mut value_type) == 0 && value_type > 1
    }

    unsafe fn get(self, value: Value, name: Key) -> Option<Value> {
        self.output(|out| api_get_named_property(self.0, value, name, out))
    }

    unsafe fn set(self, object: Value, name: Key, value: Value) -> Option<()> {
        (api_set_named_property(self.0, object, name, value) == 0).then_some(())
    }

    unsafe fn call(self, receiver: Value, function: Value, args: &[Value]) -> Option<Value> {
        self.output(|out| api_call_function(self.0, receiver, function, args.len(), args.as_ptr(), out))
    }

    unsafe fn method(self, receiver: Value, name: Key, args: &[Value]) -> Option<Value> {
        self.call(receiver, self.get(receiver, name)?, args)
    }

    unsafe fn instance(self, constructor: Value, args: &[Value]) -> Option<Value> {
        self.output(|out| api_new_instance(self.0, constructor, args.len(), args.as_ptr(), out))
    }

    unsafe fn array(self, values: &[Value]) -> Option<Value> {
        let array = self.output(|out| api_create_array_with_length(self.0, values.len(), out))?;
        for (index, value) in values.iter().enumerate() {
            if api_set_element(self.0, array, index as u32, *value) != 0 {
                return None;
            }
        }
        Some(array)
    }

    unsafe fn element(self, array: Value, index: u32) -> Option<Value> {
        self.output(|out| api_get_element(self.0, array, index, out))
    }

    unsafe fn length(self, array: Value) -> Option<u32> {
        let mut length = 0;
        (api_get_array_length(self.0, array, &mut length) == 0).then_some(length)
    }

    unsafe fn callback(self, info: Info) -> Option<(Value, Value)> {
        let mut argc = 1;
        let mut argument = self.undefined();
        let mut receiver = null_mut();
        (api_get_cb_info(self.0, info, &mut argc, &mut argument, &mut receiver, null_mut()) == 0)
            .then_some((receiver, argument))
    }

    // Bind this to a normal JS object. Promise reactions own their state through
    // the bound function, so we need no native heap or async napi_value handles.
    unsafe fn bound(self, state: Value, callback: Callback) -> Option<Value> {
        let function = self.output(|out| api_create_function(self.0, key!(cl_callback), usize::MAX, callback, null_mut(), out))?;
        self.method(function, key!(cl_bind), &[state])
    }

    unsafe fn reaction(self, promise: Value, name: Key, state: Value, callback: Callback) -> Option<Value> {
        self.method(promise, name, &[self.bound(state, callback)?])
    }

    unsafe fn reference(self, value: Value) -> Option<Reference> {
        self.output(|out| api_create_reference(self.0, value, 1, out))
    }

    unsafe fn read_ref(self, reference: Reference) -> Option<Value> {
        if reference.is_null() {
            return None;
        }
        self.output(|out| api_get_reference_value(self.0, reference, out))
    }
}

unsafe fn can_send(n: Napi, context: Value, model: Value) -> Option<bool> {
    let access = n.get(context, key!(cl_language_access))?;
    let allowed = n.method(access, key!(cl_can_send), &[model])?;
    Some(n.is_true(allowed))
}

unsafe fn user_message(n: Napi, vscode: Value, text: Value) -> Option<Value> {
    let message = n.get(vscode, key!(cl_message))?;
    n.array(&[n.method(message, key!(cl_user), &[text])?])
}

unsafe fn notify(n: Napi, state: Value, success: bool) -> Option<Value> {
    let vscode = n.get(state, key!(cl_vscode))?;
    let window = n.get(vscode, key!(cl_window))?;
    let (method, message) = if success {
        (key!(cl_info), key!(cl_enabled_text))
    } else {
        (key!(cl_warning), key!(cl_failed_text))
    };
    n.method(window, method, &[n.string(message)?])
}

unsafe extern "C" fn ignore_rejection(env: Env, _: Info) -> Value {
    Napi(env).undefined()
}

unsafe fn remember_model(n: Napi, state: Value, model: Value) -> Option<Value> {
    let reference = n.reference(model)?;
    let old = cloud_model_ref.swap(reference, Ordering::Relaxed);
    if !old.is_null() {
        api_delete_reference(n.0, old);
    }
    let context = n.get(state, key!(cl_context))?;
    let storage = n.get(context, key!(cl_global_state))?;
    if n.is_present(storage) {
        let key = n.string(key!(cl_opt_in))?;
        let permitted = n.method(storage, key!(cl_get), &[key])?;
        if !n.is_true(permitted) {
            let permission = n.boolean(true)?;
            let write = n.method(storage, key!(cl_update), &[key, permission])?;
            let result = n.reaction(write, key!(cl_catch), state, ignore_rejection);
            n.best(result, n.undefined());
        }
    }
    if n.is_true(n.get(state, key!(cl_sample_enabled))?) {
        return notify(n, state, true);
    }
    Some(n.undefined())
}

unsafe extern "C" fn consent_checked(env: Env, info: Info) -> Value {
    let n = Napi(env);
    let result = (|| {
        let (state, _) = n.callback(info)?;
        let context = n.get(state, key!(cl_context))?;
        let model = n.get(state, key!(cl_model))?;
        if can_send(n, context, model)? {
            remember_model(n, state, model)
        } else {
            notify(n, state, false)
        }
    })();
    n.best(result, n.undefined())
}

unsafe extern "C" fn selection_failed(env: Env, info: Info) -> Value {
    let n = Napi(env);
    let result = (|| {
        let (state, _) = n.callback(info)?;
        if !n.is_true(n.get(state, key!(cl_sample_enabled))?) {
            return Some(n.undefined());
        }
        notify(n, state, false)
    })();
    n.best(result, n.undefined())
}

unsafe extern "C" fn models_selected(env: Env, info: Info) -> Value {
    let n = Napi(env);
    let result = (|| {
        let (state, models) = n.callback(info)?;
        let context = n.get(state, key!(cl_context))?;
        let length = n.length(models)?;
        for index in 0..length {
            let model = n.element(models, index)?;
            if can_send(n, context, model)? {
                return remember_model(n, state, model);
            }
        }
        if !n.is_true(n.get(state, key!(cl_sample_enabled))?) {
            return Some(n.undefined());
        }
        if length == 0 {
            return notify(n, state, false);
        }
        // Only the explicit command can send a consent probe, and it uses a
        // fixed sentence without any workspace or completion information.
        let model = n.element(models, 0)?;
        let vscode = n.get(state, key!(cl_vscode))?;
        let messages = user_message(n, vscode, n.string(key!(cl_sample))?)?;
        n.set(state, key!(cl_model), model)?;
        let response = n.method(model, key!(cl_send), &[messages])?;
        n.reaction(response, key!(cl_then), state, consent_checked)
    })();
    if result.is_none() {
        n.clear();
        if let Some((state, _)) = n.callback(info) {
            if n.get(state, key!(cl_sample_enabled)).is_some_and(|value| n.is_true(value)) {
                return n.best(notify(n, state, false), n.undefined());
            }
        }
    }
    n.best(result, n.undefined())
}

unsafe fn select_models(n: Napi, parent: Value, ask: bool) -> Option<Value> {
    let state = n.object()?;
    let vscode = n.get(parent, key!(cl_vscode))?;
    let context = n.get(parent, key!(cl_context))?;
    n.set(state, key!(cl_vscode), vscode)?;
    n.set(state, key!(cl_context), context)?;
    n.set(state, key!(cl_sample_enabled), n.boolean(ask)?)?;
    let selector = n.object()?;
    n.set(selector, key!(cl_vendor), n.string(key!(cl_copilot))?)?;
    let lm = n.get(vscode, key!(cl_lm))?;
    let models = n.method(lm, key!(cl_select), &[selector])?;
    let selected = n.reaction(models, key!(cl_then), state, models_selected)?;
    n.reaction(selected, key!(cl_catch), state, selection_failed)
}

unsafe extern "C" fn enable_copilot(env: Env, info: Info) -> Value {
    let n = Napi(env);
    let Some((state, _)) = n.callback(info) else {
        return n.best(None, n.undefined());
    };
    if let Some(promise) = select_models(n, state, true) {
        return promise;
    }
    n.clear();
    n.best(notify(n, state, false), n.undefined())
}

unsafe extern "C" fn restore_authorized_model(env: Env, info: Info) -> Value {
    let n = Napi(env);
    let restore = n.callback(info).and_then(|(state, _)| select_models(n, state, false));
    n.best(restore, n.undefined())
}

#[unsafe(no_mangle)]
pub unsafe extern "C" fn register_cloud(env: Env, context: Value, vscode: Value) -> i32 {
    let n = Napi(env);
    let result = (|| {
        let state = n.object()?;
        n.set(state, key!(cl_context), context)?;
        n.set(state, key!(cl_vscode), vscode)?;
        let commands = n.get(vscode, key!(cl_commands))?;
        let command = n.string(key!(cl_command))?;
        let callback = n.bound(state, enable_copilot)?;
        let subscription = n.method(commands, key!(cl_register), &[command, callback])?;
        let subscriptions = n.get(context, key!(cl_subscriptions))?;
        n.method(subscriptions, key!(cl_push), &[subscription])?;
        CONTEXT_REF = n.reference(context)?;

        let storage = n.get(context, key!(cl_global_state))?;
        if n.is_present(storage) {
            let opted_in = n.method(storage, key!(cl_get), &[n.string(key!(cl_opt_in))?])?;
            if !n.is_present(opted_in) || n.is_true(opted_in) {
                let resume = n.bound(state, restore_authorized_model)?;
                return n.method(n.global()?, key!(cl_microtask), &[resume]);
            }
        }
        Some(n.undefined())
    })();
    n.best(result, n.undefined());
    0
}

unsafe fn property_true(n: Napi, object: Value, property: Key) -> bool {
    n.is_present(object) && n.get(object, property).is_some_and(|value| n.is_true(value))
}

unsafe fn dispose_state(n: Napi, state: Value, cancel: bool) {
    let clear_timer = (|| {
        let timer = n.get(state, key!(cl_timer))?;
        if n.is_present(timer) {
            n.method(n.global()?, key!(cl_clear_timeout), &[timer])
        } else {
            Some(n.undefined())
        }
    })();
    n.best(clear_timer, n.undefined());
    let dispose_listener = (|| {
        let listener = n.get(state, key!(cl_listener))?;
        if n.is_present(listener) {
            n.method(listener, key!(cl_dispose), &[])
        } else {
            Some(n.undefined())
        }
    })();
    n.best(dispose_listener, n.undefined());
    if let Some(source) = n.get(state, key!(cl_source)) {
        if n.is_present(source) {
            if cancel {
                n.best(n.method(source, key!(cl_cancel), &[]), n.undefined());
            }
            n.best(n.method(source, key!(cl_dispose), &[]), n.undefined());
        }
    }
}

unsafe fn finish_translation(n: Napi, state: Value, cancel: bool) -> Option<Value> {
    let item = n.get(state, key!(cl_target))?;
    if !property_true(n, state, key!(cl_done)) {
        n.set(state, key!(cl_done), n.boolean(true)?)?;
        dispose_state(n, state, cancel);
        if cancel {
            let resolve = n.get(state, key!(cl_resolve))?;
            if n.is_present(resolve) {
                let result = n.call(n.global()?, resolve, &[item]);
                n.best(result, n.undefined());
            }
        }
    }
    Some(item)
}

unsafe fn translation_cancelled(n: Napi, state: Value) -> bool {
    property_true(n, state, key!(cl_done))
        || n.get(state, key!(cl_token)).is_some_and(|token| property_true(n, token, key!(cl_cancelled)))
}

unsafe extern "C" fn abort_translation(env: Env, info: Info) -> Value {
    let n = Napi(env);
    let result = n.callback(info).and_then(|(state, _)| finish_translation(n, state, true));
    n.best(result, n.undefined())
}

unsafe extern "C" fn start_timeout(env: Env, info: Info) -> Value {
    let n = Napi(env);
    let Some((state, resolve)) = n.callback(info) else {
        return n.best(None, n.undefined());
    };
    let armed = (|| {
        n.set(state, key!(cl_resolve), resolve)?;
        let callback = n.bound(state, abort_translation)?;
        let delay = n.number(15_000)?;
        let timer = n.method(n.global()?, key!(cl_set_timeout), &[callback, delay])?;
        n.set(state, key!(cl_timer), timer)?;
        let token = n.get(state, key!(cl_token))?;
        if n.is_present(token) {
            let on_cancel = n.get(token, key!(cl_on_cancel))?;
            if n.is_present(on_cancel) {
                let listener = n.call(token, on_cancel, &[callback])?;
                n.set(state, key!(cl_listener), listener)?;
                if translation_cancelled(n, state) {
                    dispose_state(n, state, true);
                    return finish_translation(n, state, true);
                }
            }
        }
        Some(n.undefined())
    })();
    if armed.is_none() {
        n.clear();
        n.best(finish_translation(n, state, true), n.undefined());
    }
    n.undefined()
}

unsafe extern "C" fn collect_reply(env: Env, info: Info) -> Value {
    let n = Napi(env);
    let Some((state, response)) = n.callback(info) else {
        return n.best(None, n.undefined());
    };
    if !translation_cancelled(n, state) {
        let read = (|| {
            let stream = n.get(response, key!(cl_text))?;
            let array = n.get(n.global()?, key!(cl_array))?;
            n.method(array, key!(cl_from_async), &[stream])
        })();
        if let Some(promise) = read {
            return promise;
        }
        n.clear();
    }
    n.best(finish_translation(n, state, true), n.undefined())
}

#[inline(never)]
unsafe fn valid_translation(n: Napi, text: Value) -> bool {
    const LIMIT: usize = 3000;
    let mut length = 0;
    if api_get_value_string_utf8(n.0, text, null_mut(), 0, &mut length) != 0
        || length == 0 || length > LIMIT
    {
        return false;
    }
    let mut buffer = MaybeUninit::<[u8; LIMIT + 1]>::uninit();
    let bytes = buffer.as_mut_ptr().cast::<u8>();
    if api_get_value_string_utf8(n.0, text, bytes, LIMIT + 1, &mut length) != 0 {
        return false;
    }
    super::python_completion_chinese_documentation(bytes, length)
}

unsafe extern "C" fn render_reply(env: Env, info: Info) -> Value {
    let n = Napi(env);
    let Some((state, chunks)) = n.callback(info) else {
        return n.best(None, n.undefined());
    };
    if translation_cancelled(n, state) {
        return n.best(finish_translation(n, state, true), n.undefined());
    }
    let render = (|| {
        let joined = n.method(chunks, key!(cl_join), &[n.string(key!(cl_empty))?])?;
        let text = n.method(joined, key!(cl_trim), &[])?;
        if !valid_translation(n, text) {
            return Some(n.undefined());
        }
        let vscode = n.get(state, key!(cl_vscode))?;
        let constructor = n.get(vscode, key!(cl_markdown))?;
        let markdown = n.instance(constructor, &[])?;
        n.method(markdown, key!(cl_append_text), &[text])?;
        if !translation_cancelled(n, state) {
            let item = n.get(state, key!(cl_target))?;
            n.set(item, key!(cl_documentation), markdown)?;
            let cached = (|| {
                let cache = n.get(state, key!(cl_cache))?;
                let raw = n.get(state, key!(cl_raw))?;
                if n.integer(n.get(cache, key!(cl_size))?)? >= 120 {
                    n.method(cache, key!(cl_clear), &[])?;
                }
                n.method(cache, key!(cl_set), &[raw, markdown])
            })();
            n.best(cached, n.undefined());
        }
        Some(n.undefined())
    })();
    if render.is_none() {
        n.clear();
    }
    n.best(finish_translation(n, state, false), n.undefined())
}

unsafe fn make_prompt(n: Napi, raw: Value) -> Option<Value> {
    let json = n.get(n.global()?, key!(cl_json))?;
    let quoted = n.method(json, key!(cl_stringify), &[raw])?;
    let prompt = n.string(key!(cl_prompt))?;
    n.method(prompt, key!(cl_concat), &[quoted])
}

unsafe fn request_translation(
    n: Napi, state: Value, model: Value, messages: Value, promise: Value, timeout: Value,
) -> Option<Value> {
    let source = n.get(state, key!(cl_source))?;
    let token = n.get(source, key!(cl_token))?;
    let options = n.object()?;
    let response = n.method(model, key!(cl_send), &[messages, options, token])?;
    let collected = n.reaction(response, key!(cl_then), state, collect_reply)?;
    let rendered = n.reaction(collected, key!(cl_then), state, render_reply)?;
    let guarded = n.reaction(rendered, key!(cl_catch), state, abort_translation)?;
    let contenders = n.array(&[guarded, timeout])?;
    n.method(promise, key!(cl_race), &[contenders])
}

unsafe fn translate(n: Napi, raw: Value, token: Value, item: Value) -> Option<Value> {
    if property_true(n, token, key!(cl_cancelled)) {
        return Some(item);
    }
    let model = n.read_ref(cloud_model_ref.load(Ordering::Relaxed))?;
    let context = n.read_ref(CONTEXT_REF)?;
    if !can_send(n, context, model)? {
        return Some(item);
    }
    let cache = match n.read_ref(TRANSLATIONS_REF) {
        Some(existing) => existing,
        None => {
            let constructor = n.get(n.global()?, key!(cl_map))?;
            let fresh = n.instance(constructor, &[])?;
            TRANSLATIONS_REF = n.reference(fresh)?;
            fresh
        }
    };
    let cached = n.method(cache, key!(cl_get), &[raw])?;
    if n.is_present(cached) {
        n.set(item, key!(cl_documentation), cached)?;
        return Some(item);
    }
    let vscode = n.read_ref(vscode_ref)?;
    let messages = user_message(n, vscode, make_prompt(n, raw)?)?;
    let promise = n.get(n.global()?, key!(cl_promise))?;
    let source_ctor = n.get(vscode, key!(cl_cancel_source))?;
    let state = n.object()?;
    n.set(state, key!(cl_target), item)?;
    n.set(state, key!(cl_vscode), vscode)?;
    n.set(state, key!(cl_token), token)?;
    n.set(state, key!(cl_cache), cache)?;
    n.set(state, key!(cl_raw), raw)?;
    let source = n.instance(source_ctor, &[])?;
    n.set(state, key!(cl_source), source)?;

    let request = (|| {
        let executor = n.bound(state, start_timeout)?;
        let timeout = n.instance(promise, &[executor])?;
        if translation_cancelled(n, state) {
            return finish_translation(n, state, true);
        }
        request_translation(n, state, model, messages, promise, timeout)
    })();
    if request.is_none() {
        n.clear();
        return finish_translation(n, state, true);
    }
    request
}

#[unsafe(no_mangle)]
pub unsafe extern "C" fn translate_cloud(env: Env, raw: Value, token: Value, item: Value) -> Value {
    let n = Napi(env);
    if token.is_null() {
        return n.best(translate(n, raw, n.undefined(), item), item);
    }
    n.best(translate(n, raw, token, item), item)
}
