.intel_syntax noprefix

.equ act_context, 48
.equ act_argc, 56
.equ act_global, 64
.equ act_process, 72
.equ act_method, 80
.equ act_path, 88
.equ act_module, 96
.equ act_require, 104
.equ act_vscode, 112
.equ act_languages, 120
.equ act_selector_entry, 128
.equ act_python, 136
.equ act_temp, 144
.equ act_subscription, 152
.equ act_subscriptions, 160
.equ act_reference, 168
.equ act_arg0, 176
.equ act_arg1, 184
.equ act_arg2, 192
.equ act_arg3, 200
.equ act_arg4, 208
.equ act_arg5, 216
.equ act_frame, 224

.macro act_check api
    call qword ptr [rip + api_\api]
    test eax, eax
    jne .Lactivate_failure
.endm

.macro act_get object, key, result
    mov rcx, rbx
    mov rdx, [rsp + \object]
    lea r8, [rip + \key]
    lea r9, [rsp + \result]
    act_check get_named_property
.endm

.macro act_set object, key, value
    mov rcx, rbx
    mov rdx, [rsp + \object]
    lea r8, [rip + \key]
    mov r9, [rsp + \value]
    act_check set_named_property
.endm

.macro act_string label, result
    mov rcx, rbx
    lea rdx, [rip + \label]
    mov r8, -1
    lea r9, [rsp + \result]
    act_check create_string_utf8
.endm

.macro act_call receiver, function, argc, result
    mov rcx, rbx
    mov rdx, [rsp + \receiver]
    mov r8, [rsp + \function]
    mov r9d, \argc
    lea rax, [rsp + act_arg0]
    mov [rsp + 32], rax
    lea rax, [rsp + \result]
    mov [rsp + 40], rax
    act_check call_function
.endm

.macro act_object result
    mov rcx, rbx
    lea rdx, [rsp + \result]
    act_check create_object
.endm

.macro act_selector scheme, index
    act_object act_selector_entry
    act_set act_selector_entry, .Lname_language, act_python
    act_string \scheme, act_temp
    act_set act_selector_entry, .Lname_scheme, act_temp
    mov rcx, rbx
    mov rdx, [rsp + act_arg0]
    mov r8d, \index
    mov r9, [rsp + act_selector_entry]
    act_check set_element
.endm

.macro act_callback name, callback
    mov rcx, rbx
    lea rdx, [rip + \name]
    mov r8, -1
    lea r9, [rip + \callback]
    mov qword ptr [rsp + 32], 0
    lea rax, [rsp + act_temp]
    mov [rsp + 40], rax
    act_check create_function
    act_set act_arg1, \name, act_temp
.endm

.text
.globl activate
.seh_proc activate
activate:
    push rbx
    .seh_pushreg rbx
    sub rsp, act_frame
    .seh_stackalloc act_frame
    .seh_endprologue
    mov rbx, rcx
    mov qword ptr [rsp + act_reference], 0
    cmp qword ptr [rip + vscode_ref], 0
    jne .Lactivate_undefined

    mov qword ptr [rsp + act_argc], 1
    lea r8, [rsp + act_argc]
    lea r9, [rsp + act_context]
    mov qword ptr [rsp + 32], 0
    mov qword ptr [rsp + 40], 0
    act_check get_cb_info
    cmp qword ptr [rsp + act_argc], 0
    je .Lactivate_failure

    # Anchor require to the extension so VS Code resolves its own API object.
    act_get act_context, .Lname_as_absolute_path, act_method
    act_string .Lpackage_json, act_arg0
    act_call act_context, act_method, 1, act_path
    mov rcx, rbx
    lea rdx, [rsp + act_global]
    act_check get_global
    act_get act_global, .Lname_process, act_process
    act_get act_process, .Lname_get_builtin_module, act_method
    act_string .Lnode_module, act_arg0
    act_call act_process, act_method, 1, act_module
    act_get act_module, .Lname_create_require, act_method
    mov rax, [rsp + act_path]
    mov [rsp + act_arg0], rax
    act_call act_module, act_method, 1, act_require
    act_string .Lvscode_name, act_arg0
    act_call act_global, act_require, 1, act_vscode

    act_get act_context, .Lname_subscriptions, act_subscriptions
    act_get act_vscode, .Lname_languages, act_languages
    act_get act_languages, .Lname_register, act_method
    mov rcx, rbx
    mov edx, 2
    lea r8, [rsp + act_arg0]
    act_check create_array_with_length
    act_string .Lpython, act_python
    act_selector .Lfile, 0
    act_selector .Luntitled, 1

    act_object act_arg1
    act_callback .Lname_provide, provide_completion
    act_callback .Lname_resolve, resolve_completion
    act_string .Ldot, act_arg2
    act_string .Lbracket, act_arg3
    act_string .Lsingle_quote, act_arg4
    act_string .Ldouble_quote, act_arg5

    mov rcx, rbx
    mov rdx, [rsp + act_vscode]
    mov r8d, 1
    lea r9, [rsp + act_reference]
    act_check create_reference
    act_call act_languages, act_method, 6, act_subscription
    act_get act_subscriptions, .Lname_push, act_method
    mov rax, [rsp + act_subscription]
    mov [rsp + act_arg0], rax
    act_call act_subscriptions, act_method, 1, act_temp
    mov rax, [rsp + act_reference]
    mov [rip + vscode_ref], rax
    mov rcx, rbx
    mov rdx, [rsp + act_context]
    mov r8, [rsp + act_vscode]
    call register_cloud
    mov rcx, rbx
    mov rdx, [rsp + act_context]
    mov r8, [rsp + act_vscode]
    call register_library_docs

.Lactivate_undefined:
    mov rcx, rbx
    lea rdx, [rsp + act_temp]
    call qword ptr [rip + api_get_undefined]
    test eax, eax
    jne .Lactivate_null
    mov rax, [rsp + act_temp]
    jmp .Lactivate_return
.Lactivate_failure:
    mov dword ptr [rsp + act_argc], eax
    mov rdx, [rsp + act_reference]
    test rdx, rdx
    je .Lactivate_throw
    mov rcx, rbx
    call qword ptr [rip + api_delete_reference]
.Lactivate_throw:
    cmp dword ptr [rsp + act_argc], 10
    je .Lactivate_null
    mov rcx, rbx
    xor edx, edx
    lea r8, [rip + .Lactivate_error]
    call qword ptr [rip + api_throw_error]
.Lactivate_null:
    xor eax, eax
.Lactivate_return:
    add rsp, act_frame
    pop rbx
    ret
.seh_endproc

.bss
.p2align 3
.globl vscode_ref
vscode_ref:
    .zero 8

.section .rdata,"dr"
.Lname_as_absolute_path: .asciz "asAbsolutePath"
.Lpackage_json: .asciz "package.json"
.Lname_process: .asciz "process"
.Lname_get_builtin_module: .asciz "getBuiltinModule"
.Lnode_module: .asciz "node:module"
.Lname_create_require: .asciz "createRequire"
.Lvscode_name: .asciz "vscode"
.Lname_subscriptions: .asciz "subscriptions"
.Lname_languages: .asciz "languages"
.Lname_register: .asciz "registerCompletionItemProvider"
.Lname_language: .asciz "language"
.Lname_scheme: .asciz "scheme"
.Lpython: .asciz "python"
.Lfile: .asciz "file"
.Luntitled: .asciz "untitled"
.Lname_provide: .asciz "provideCompletionItems"
.Lname_resolve: .asciz "resolveCompletionItem"
.Ldot: .asciz "."
.Lbracket: .asciz "["
.Lsingle_quote: .byte 39, 0
.Ldouble_quote: .byte 34, 0
.Lname_push: .asciz "push"
.Lactivate_error: .asciz "Python completion activation failed"
