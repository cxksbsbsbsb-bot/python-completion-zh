.intel_syntax noprefix
.include "catalog-data.inc"

# VS Code runs this Node-API library in its Windows x64 extension host.
# Entry point and callbacks follow the Microsoft x64 calling convention.
.text
.global napi_register_module_v1
.global node_api_module_get_api_version_v1

node_api_module_get_api_version_v1:
    mov eax, 8
    ret

napi_register_module_v1:
    push rbx
    push rsi
    push rdi
    push r12
    push r13
    sub rsp, 64
    mov rbx, rcx
    mov rsi, rdx
    xor ecx, ecx
    call GetModuleHandleW
    mov rdi, rax
    lea r12, [rip + api_names]
    lea r13, [rip + api_get_cb_info]
.Lbind_api:
    movsxd rdx, dword ptr [r12]
    test edx, edx
    jz .Lregister
    lea rax, [rip + api_names]
    add rdx, rax
    mov rcx, rdi
    call GetProcAddress
    test rax, rax
    jz .Lregister_failed
    mov [r13], rax
    add r12, 4
    add r13, 8
    jmp .Lbind_api
.Lregister:
    lea rdx, [rip + export_lookup]
    lea r8, [rip + lookup]
    call .Lexport
    test eax, eax
    jnz .Lregister_failed
    lea rdx, [rip + export_docs]
    lea r8, [rip + documentation]
    call .Lexport
    test eax, eax
    jnz .Lregister_failed
    lea rdx, [rip + export_activate]
    lea r8, [rip + activate]
    call .Lexport
    test eax, eax
    jnz .Lregister_failed
    mov rax, rsi
    jmp .Lregister_done
.Lregister_failed:
    xor eax, eax
.Lregister_done:
    add rsp, 64
    pop r13
    pop r12
    pop rdi
    pop rsi
    pop rbx
    ret

# Register a Node-API callback. rbx = environment, rsi = exports,
# rdx = UTF-8 property name, r8 = callback.
.Lexport:
    sub rsp, 72
    mov [rsp + 56], rdx
    mov r9, r8
    mov r8, -1
    xor eax, eax
    mov [rsp + 32], rax
    lea rax, [rsp + 48]
    mov [rsp + 40], rax
    mov rcx, rbx
    call [rip + api_create_function]
    test eax, eax
    jnz .Lexport_done
    mov rcx, rbx
    mov rdx, rsi
    mov r8, [rsp + 56]
    mov r9, [rsp + 48]
    call [rip + api_set_named_property]
.Lexport_done:
    add rsp, 72
    ret

# Buffer input, one record per item: kind + 1, input flags + 1, UTF-8 key, NUL.
# Output Uint32Array: low word is the documentation ID; bit 16 means an
# import needs lazy edits, bit 17 means a catalog hit. A key may be qualified.
lookup:
    push rbx
    push rsi
    push rdi
    push r12
    push r13
    push r14
    push r15
    sub rsp, 128
    mov rbx, rcx
    mov qword ptr [rsp + 48], 1
    lea r8, [rsp + 48]
    lea r9, [rsp + 56]
    xor eax, eax
    mov [rsp + 32], rax
    mov [rsp + 40], rax
    call [rip + api_get_cb_info]
    test eax, eax
    jnz .Llookup_failed
    cmp qword ptr [rsp + 48], 1
    jne .Llookup_failed
    mov rcx, rbx
    mov rdx, [rsp + 56]
    lea r8, [rsp + 64]
    lea r9, [rsp + 72]
    call [rip + api_get_buffer_info]
    test eax, eax
    jnz .Llookup_failed
    mov rsi, [rsp + 64]
    mov rdi, [rsp + 72]
    add rdi, rsi
    mov rax, rsi
    xor r12d, r12d
.Lcount:
    cmp rax, rdi
    jae .Lallocate
    cmp byte ptr [rax], 1
    adc r12d, 0
    inc rax
    jmp .Lcount
.Lallocate:
    mov rcx, rbx
    lea rdx, [r12 * 4]
    lea r8, [rsp + 80]
    lea r9, [rsp + 88]
    call [rip + api_create_arraybuffer]
    test eax, eax
    jnz .Llookup_failed
    mov r13, [rsp + 80]
    mov r14d, r12d
.Lrecord:
    test r14d, r14d
    jz .Lreturn_ids
    lea rax, [rsi + 2]
    cmp rax, rdi
    jae .Llookup_failed
    movzx r15d, byte ptr [rsi]
    movzx eax, byte ptr [rsi + 1]
    dec eax
    and eax, 1
    shl eax, 16
    mov [rsp + 96], eax
    add rsi, 2
    mov rcx, rsi
    mov r8d, 2166136261
    xor r10d, r10d
.Lhash:
    cmp rsi, rdi
    jae .Llookup_failed
    movzx eax, byte ptr [rsi]
    test eax, eax
    jz .Lhash_done
    inc rsi
    xor r8d, eax
    imul r8d, r8d, 16777619
    cmp al, '.'
    cmove r10, rsi
    jmp .Lhash
.Lhash_done:
    mov rdx, rsi
    sub rdx, rcx
    inc rsi
    mov [rsp + 104], r10
    call .Lfind
    test rax, rax
    jz .Lqualified_miss
    movzx edx, word ptr [rax + 18]
    test edx, edx
    jnz .Lqualified
    jmp .Lkind
.Lqualified_miss:
    mov rcx, [rsp + 104]
    test rcx, rcx
    jz .Lgeneric
    lea rdx, [rsi - 1]
    sub rdx, rcx
    mov r10, rcx
    lea r11, [rsi - 1]
    mov r8d, 2166136261
.Lhash_member:
    cmp r10, r11
    jae .Lfind_member
    movzx eax, byte ptr [r10]
    inc r10
    xor r8d, eax
    imul r8d, r8d, 16777619
    jmp .Lhash_member
.Lfind_member:
    call .Lfind
    test rax, rax
    jz .Lgeneric
.Lkind:
    cmp r15d, 14
    je .Lkeyword
    cmp r15d, 9
    je .Lmodule
    cmp r15d, 2
    je .Lmember
    cmp qword ptr [rsp + 104], 0
    jne .Lgeneric
    cmp r15d, 3
    je .Lsymbol
    cmp r15d, 4
    je .Lsymbol
    cmp r15d, 7
    jne .Lgeneric
.Lsymbol:
    movzx edx, word ptr [rax + 12]
    jmp .Lhit
.Lkeyword:
    movzx edx, word ptr [rax + 10]
    jmp .Lhit
.Lmember:
    movzx edx, word ptr [rax + 14]
    jmp .Lhit
.Lmodule:
    movzx edx, word ptr [rax + 16]
    jmp .Lhit
.Lqualified:
    cmp r15d, 14
    je .Lgeneric
    cmp r15d, 15
    je .Lgeneric
    cmp r15d, 17
    je .Lgeneric
.Lhit:
    test edx, edx
    jz .Lgeneric
    or edx, 0x20000
    jmp .Lstore
.Lgeneric:
    mov edx, 28
    test r15d, r15d
    jz .Lstore
    cmp r15d, 27
    cmovbe edx, r15d
.Lstore:
    or edx, [rsp + 96]
    mov [r13], edx
    add r13, 4
    dec r14d
    jmp .Lrecord
.Lreturn_ids:
    mov rcx, rbx
    mov edx, 6                  # napi_uint32_array
    mov r8, r12
    mov r9, [rsp + 88]
    mov qword ptr [rsp + 32], 0
    lea rax, [rsp + 112]
    mov [rsp + 40], rax
    call [rip + api_create_typedarray]
    test eax, eax
    jnz .Llookup_failed
    mov rax, [rsp + 112]
    jmp .Llookup_done
.Llookup_failed:
    xor eax, eax
.Llookup_done:
    add rsp, 128
    pop r15
    pop r14
    pop r13
    pop r12
    pop rdi
    pop rsi
    pop rbx
    ret

# Find a UTF-8 key in the immutable open-addressed catalog. rcx = key,
# rdx = length, r8d = FNV-1a hash. Neither keys nor documents are copied.
.global catalog_find
catalog_find:
.Lfind:
    cmp rdx, 65535
    ja .Lnot_found
    mov r9d, r8d
.Lprobe:
    and r9d, CATALOG_MASK
    lea rax, [r9 + r9 * 4]
    lea r10, [rip + catalog_table]
    lea rax, [r10 + rax * 4]
    mov r10d, [rax + 4]
    test r10d, r10d
    jz .Lnot_found
    cmp [rax], r8d
    jne .Lnext_slot
    cmp [rax + 8], dx
    jne .Lnext_slot
    lea r11, [rip + catalog_strings]
    add r11, r10
    mov r10, rdx
.Lkey_equal:
    test r10, r10
    jz .Lfound
    dec r10
    push rdx
    mov dl, [r11 + r10]
    cmp [rcx + r10], dl
    pop rdx
    je .Lkey_equal
.Lnext_slot:
    inc r9d
    jmp .Lprobe
.Lnot_found:
    xor eax, eax
.Lfound:
    ret

# Expose the UTF-8 bodies once during activation. Each body has a stable ID.
documentation:
    push rbx
    push rsi
    push rdi
    push r12
    push r13
    sub rsp, 48
    mov rbx, rcx
    mov edx, DOCUMENT_COUNT + 1
    lea r8, [rsp + 32]
    call [rip + api_create_array_with_length]
    test eax, eax
    jnz .Ldocumentation_failed
    mov rsi, [rsp + 32]
    xor edi, edi
    lea r12, [rip + document_table]
    lea r13, [rip + catalog_strings]
.Ldocumentation_item:
    mov ecx, [r12 + rdi * 4]
    lea rdx, [r13 + rcx]
    mov rcx, rbx
    mov r8, -1
    lea r9, [rsp + 40]
    call [rip + api_create_string_utf8]
    test eax, eax
    jnz .Ldocumentation_failed
    mov rcx, rbx
    mov rdx, rsi
    mov r8d, edi
    mov r9, [rsp + 40]
    call [rip + api_set_element]
    test eax, eax
    jnz .Ldocumentation_failed
    inc edi
    cmp edi, DOCUMENT_COUNT + 1
    jb .Ldocumentation_item
    mov rax, rsi
    jmp .Ldocumentation_done
.Ldocumentation_failed:
    xor eax, eax
.Ldocumentation_done:
    add rsp, 48
    pop r13
    pop r12
    pop rdi
    pop rsi
    pop rbx
    ret

.section .rdata,"dr"
export_lookup: .asciz "lookup"
export_docs: .asciz "documentation"
export_activate: .asciz "activate"
api_names:
.long api_name_get_cb_info - api_names
.long api_name_get_buffer_info - api_names
.long api_name_create_arraybuffer - api_names
.long api_name_create_typedarray - api_names
.long api_name_create_function - api_names
.long api_name_set_named_property - api_names
.long api_name_create_array_with_length - api_names
.long api_name_create_string_utf8 - api_names
.long api_name_set_element - api_names
.long api_name_get_named_property - api_names
.long api_name_get_global - api_names
.long api_name_call_function - api_names
.long api_name_get_undefined - api_names
.long api_name_create_object - api_names
.long api_name_create_reference - api_names
.long api_name_get_reference_value - api_names
.long api_name_delete_reference - api_names
.long api_name_get_element - api_names
.long api_name_get_array_length - api_names
.long api_name_get_value_bool - api_names
.long api_name_get_value_uint32 - api_names
.long api_name_get_value_string_utf8 - api_names
.long api_name_create_uint32 - api_names
.long api_name_strict_equals - api_names
.long api_name_get_boolean - api_names
.long api_name_new_instance - api_names
.long api_name_typeof - api_names
.long api_name_get_value_int32 - api_names
.long api_name_create_array - api_names
.long api_name_throw_error - api_names
.long api_name_is_exception_pending - api_names
.long api_name_get_and_clear_last_exception - api_names
.long api_name_create_external - api_names
.long api_name_get_value_external - api_names
.long 0
api_name_get_cb_info: .asciz "napi_get_cb_info"
api_name_get_buffer_info: .asciz "napi_get_buffer_info"
api_name_create_arraybuffer: .asciz "napi_create_arraybuffer"
api_name_create_typedarray: .asciz "napi_create_typedarray"
api_name_create_function: .asciz "napi_create_function"
api_name_set_named_property: .asciz "napi_set_named_property"
api_name_create_array_with_length: .asciz "napi_create_array_with_length"
api_name_create_string_utf8: .asciz "napi_create_string_utf8"
api_name_set_element: .asciz "napi_set_element"
api_name_get_named_property: .asciz "napi_get_named_property"
api_name_get_global: .asciz "napi_get_global"
api_name_call_function: .asciz "napi_call_function"
api_name_get_undefined: .asciz "napi_get_undefined"
api_name_create_object: .asciz "napi_create_object"
api_name_create_reference: .asciz "napi_create_reference"
api_name_get_reference_value: .asciz "napi_get_reference_value"
api_name_delete_reference: .asciz "napi_delete_reference"
api_name_get_element: .asciz "napi_get_element"
api_name_get_array_length: .asciz "napi_get_array_length"
api_name_get_value_bool: .asciz "napi_get_value_bool"
api_name_get_value_uint32: .asciz "napi_get_value_uint32"
api_name_get_value_string_utf8: .asciz "napi_get_value_string_utf8"
api_name_create_uint32: .asciz "napi_create_uint32"
api_name_strict_equals: .asciz "napi_strict_equals"
api_name_get_boolean: .asciz "napi_get_boolean"
api_name_new_instance: .asciz "napi_new_instance"
api_name_typeof: .asciz "napi_typeof"
api_name_get_value_int32: .asciz "napi_get_value_int32"
api_name_create_array: .asciz "napi_create_array"
api_name_throw_error: .asciz "napi_throw_error"
api_name_is_exception_pending: .asciz "napi_is_exception_pending"
api_name_get_and_clear_last_exception: .asciz "napi_get_and_clear_last_exception"
api_name_create_external: .asciz "napi_create_external"
api_name_get_value_external: .asciz "napi_get_value_external"

.bss
.balign 8
.global api_get_cb_info
api_get_cb_info: .space 8
.global api_get_buffer_info
api_get_buffer_info: .space 8
.global api_create_arraybuffer
api_create_arraybuffer: .space 8
.global api_create_typedarray
api_create_typedarray: .space 8
.global api_create_function
api_create_function: .space 8
.global api_set_named_property
api_set_named_property: .space 8
.global api_create_array_with_length
api_create_array_with_length: .space 8
.global api_create_string_utf8
api_create_string_utf8: .space 8
.global api_set_element
api_set_element: .space 8
.global api_get_named_property
api_get_named_property: .space 8
.global api_get_global
api_get_global: .space 8
.global api_call_function
api_call_function: .space 8
.global api_get_undefined
api_get_undefined: .space 8
.global api_create_object
api_create_object: .space 8
.global api_create_reference
api_create_reference: .space 8
.global api_get_reference_value
api_get_reference_value: .space 8
.global api_delete_reference
api_delete_reference: .space 8
.global api_get_element
api_get_element: .space 8
.global api_get_array_length
api_get_array_length: .space 8
.global api_get_value_bool
api_get_value_bool: .space 8
.global api_get_value_uint32
api_get_value_uint32: .space 8
.global api_get_value_string_utf8
api_get_value_string_utf8: .space 8
.global api_create_uint32
api_create_uint32: .space 8
.global api_strict_equals
api_strict_equals: .space 8
.global api_get_boolean
api_get_boolean: .space 8
.global api_new_instance
api_new_instance: .space 8
.global api_typeof
api_typeof: .space 8
.global api_get_value_int32
api_get_value_int32: .space 8
.global api_create_array
api_create_array: .space 8
.global api_throw_error
api_throw_error: .space 8
.global api_is_exception_pending
api_is_exception_pending: .space 8
.global api_get_and_clear_last_exception
api_get_and_clear_last_exception: .space 8
.global api_create_external
api_create_external: .space 8
.global api_get_value_external
api_get_value_external: .space 8

.section .drectve
.ascii " -export:napi_register_module_v1 -export:node_api_module_get_api_version_v1"
