.intel_syntax noprefix

# Node-API calls use the environment kept in rbx. Stack slots 0–47 hold
# outgoing arguments and slot 48 holds the transient method handle.
.macro FRAME space
    push rbx
    .seh_pushreg rbx
    push rsi
    .seh_pushreg rsi
    push rdi
    .seh_pushreg rdi
    push r12
    .seh_pushreg r12
    push r13
    .seh_pushreg r13
    push r14
    .seh_pushreg r14
    push r15
    .seh_pushreg r15
    .if \space > 4096
        test byte ptr [rsp - 4096], 0
    .endif
    .if \space > 2048
        test byte ptr [rsp - \space], 0
    .endif
    sub rsp, \space
    .seh_stackalloc \space
    .seh_endprologue
    mov rbx, rcx
.endm
.macro RETURN space
    add rsp, \space
    pop r15
    pop r14
    pop r13
    pop r12
    pop rdi
    pop rsi
    pop rbx
    ret
    .seh_endproc
.endm
.macro PROP object, name, result
    mov rcx, rbx
    mov rdx, [rsp + \object]
    lea r8, [rip + \name]
    lea r9, [rsp + \result]
    call [rip + api_get_named_property]
.endm
.macro SET_PROP object, name, value
    mov rcx, rbx
    mov rdx, [rsp + \object]
    lea r8, [rip + \name]
    mov r9, [rsp + \value]
    call [rip + api_set_named_property]
.endm
.macro GET_INDEX array, index, result
    mov rcx, rbx
    mov rdx, [rsp + \array]
    mov r8d, \index
    lea r9, [rsp + \result]
    call [rip + api_get_element]
.endm
.macro SET_INDEX array, index, value
    mov rcx, rbx
    mov rdx, [rsp + \array]
    mov r8d, \index
    mov r9, [rsp + \value]
    call [rip + api_set_element]
.endm
.macro METHOD object, name, argc, args, result
    PROP \object, \name, 48
    test eax, eax
    jnz .Lmethod_done\@
    mov rcx, rbx
    mov rdx, [rsp + \object]
    mov r8, [rsp + 48]
    mov r9d, \argc
    lea rax, [rsp + \args]
    mov [rsp + 32], rax
    lea rax, [rsp + \result]
    mov [rsp + 40], rax
    call [rip + api_call_function]
.Lmethod_done\@:
.endm
.macro TEXT source, result
    lea rdx, [rip + \source]
    mov rcx, rbx
    mov r8, -1
    lea r9, [rsp + \result]
    call [rip + api_create_string_utf8]
.endm
.macro VALUE_NUMBER value, result
    mov rcx, rbx
    mov edx, \value
    lea r8, [rsp + \result]
    call [rip + api_create_uint32]
.endm
.macro READ_NUMBER value, result
    mov rcx, rbx
    mov rdx, [rsp + \value]
    lea r8, [rsp + \result]
    call [rip + api_get_value_uint32]
.endm
.macro READ_BOOL value, result
    mov rcx, rbx
    mov rdx, [rsp + \value]
    lea r8, [rsp + \result]
    call [rip + api_get_value_bool]
.endm
.macro READ_TYPE value
    mov rcx, rbx
    mov rdx, [rsp + \value]
    lea r8, [rsp + 56]
    call [rip + api_typeof]
    mov eax, [rsp + 56]
.endm
.macro NEW_ARRAY count, result
    mov rcx, rbx
    mov edx, \count
    lea r8, [rsp + \result]
    call [rip + api_create_array_with_length]
.endm
.macro NEW_OBJECT result
    mov rcx, rbx
    lea rdx, [rsp + \result]
    call [rip + api_create_object]
.endm
.macro CALLBACK_ARGS count, result, data
    mov qword ptr [rsp + 56], \count
    mov rcx, rbx
    lea r8, [rsp + 56]
    lea r9, [rsp + \result]
    mov qword ptr [rsp + 32], 0
    lea rax, [rsp + \data]
    mov [rsp + 40], rax
    call [rip + api_get_cb_info]
.endm
.macro GET_REFERENCE source, result
    mov rcx, rbx
    mov rdx, \source
    lea r8, [rsp + \result]
    call [rip + api_get_reference_value]
.endm
.macro GET_VSCODE result
    GET_REFERENCE [rip + vscode_ref], \result
.endm

.text
.global provide_completion
.global resolve_completion

# State array: document, position, token, trigger character, version,
# wrapped item, upstream index, upstream label, upstream sort text,
# original label description, original kind, deferred flags, upstream docs.
    .seh_proc provide_completion
provide_completion:
    FRAME 144
    CALLBACK_ARGS 4, 64, 112
    test eax, eax
    jnz .Lprovide_empty
    cmp qword ptr [rsp + 56], 4
    jne .Lprovide_empty
    PROP 80, s_cancelled, 96
    mov byte ptr [rsp + 104], 0
    READ_BOOL 96, 104
    cmp byte ptr [rsp + 104], 0
    jne .Lprovide_empty
    NEW_ARRAY 13, 112
    SET_INDEX 112, 0, 64
    SET_INDEX 112, 1, 72
    SET_INDEX 112, 2, 80
    PROP 88, s_trigger_character, 96
    SET_INDEX 112, 3, 96
    PROP 64, s_version, 96
    SET_INDEX 112, 4, 96
    mov rcx, rbx
    mov rdx, [rsp + 112]
    xor r8d, r8d
    xor r9d, r9d
    call dispatch
    jmp .Lprovide_done
.Lprovide_empty:
    xor eax, eax
.Lprovide_done:
    RETURN 144

    .seh_proc resolve_completion
resolve_completion:
    FRAME 160
    CALLBACK_ARGS 2, 64, 96
    test eax, eax
    jnz .Lresolve_empty
    PROP 64, s_lazy_state, 80
    READ_TYPE 80
    cmp eax, 6                   # napi_object
    jne .Lresolve_item
    SET_INDEX 80, 2, 72
    SET_INDEX 80, 5, 64
    GET_INDEX 80, 11, 88
    READ_NUMBER 88, 108
    cmp dword ptr [rsp + 108], 2
    jne .Lresolve_lookup
    GET_INDEX 80, 12, 88
    READ_TYPE 88
    cmp eax, 4
    je .Lresolve_existing
    cmp eax, 6
    jne .Lresolve_lookup
.Lresolve_existing:
    GET_INDEX 80, 0, 112
    PROP 112, s_version, 120
    READ_NUMBER 120, 128
    GET_INDEX 80, 4, 120
    READ_NUMBER 120, 132
    mov eax, [rsp + 128]
    cmp eax, [rsp + 132]
    jne .Lresolve_item
    mov rcx, rbx
    mov rdx, [rsp + 88]
    mov r8, [rsp + 72]
    mov r9, [rsp + 64]
    call translate_existing
    jmp .Lresolve_done
.Lresolve_lookup:
    GET_INDEX 80, 6, 88
    READ_NUMBER 88, 104
    mov r8d, [rsp + 104]
    inc r8d
    mov rcx, rbx
    mov rdx, [rsp + 80]
    mov r9d, [rsp + 108]
    call dispatch
    test rax, rax
    jnz .Lresolve_done
.Lresolve_item:
    mov rax, [rsp + 64]
    jmp .Lresolve_done
.Lresolve_empty:
    xor eax, eax
.Lresolve_done:
    RETURN 160

# Start a public completion command, reserving this document and position
# until it settles. Its recursive call to this provider sees the reservation.
    .seh_proc dispatch
dispatch:
    FRAME 256
    mov [rsp + 64], rdx
    mov [rsp + 72], r8d
    mov [rsp + 76], r9d
    GET_INDEX 64, 0, 80
    GET_INDEX 64, 1, 88
    GET_INDEX 64, 2, 96
    PROP 96, s_cancelled, 104
    mov byte ptr [rsp + 112], 0
    READ_BOOL 104, 112
    cmp byte ptr [rsp + 112], 0
    jne .Ldispatch_empty
    PROP 80, s_version, 104
    READ_NUMBER 104, 116
    GET_INDEX 64, 4, 104
    READ_NUMBER 104, 120
    mov eax, [rsp + 116]
    cmp eax, [rsp + 120]
    jne .Ldispatch_empty
    cmp dword ptr [rsp + 76], 0
    jne .Lresolve_position
    PROP 88, s_line, 104
    READ_NUMBER 104, 124
    PROP 88, s_character, 104
    READ_NUMBER 104, 128
    mov rsi, [rip + request_head]
.Lrecursive:
    test rsi, rsi
    jz .Lreserve
    mov eax, [rsp + 124]
    cmp [rsi + 16], eax
    jne .Lrecursive_next
    mov eax, [rsp + 128]
    cmp [rsi + 20], eax
    jne .Lrecursive_next
    GET_REFERENCE [rsi + 8], 136
    GET_INDEX 136, 0, 144
    mov rcx, rbx
    mov rdx, [rsp + 80]
    mov r8, [rsp + 144]
    lea r9, [rsp + 112]
    call [rip + api_strict_equals]
    cmp byte ptr [rsp + 112], 0
    jne .Ldispatch_empty
.Lrecursive_next:
    mov rsi, [rsi]
    jmp .Lrecursive
.Lresolve_position:
    PROP 88, s_line, 104
    READ_NUMBER 104, 124
    PROP 88, s_character, 104
    READ_NUMBER 104, 128
.Lreserve:
    call GetProcessHeap
    mov rcx, rax
    mov edx, 8
    mov r8d, 32
    call HeapAlloc
    test rax, rax
    jz .Ldispatch_empty
    mov rsi, rax
    mov eax, [rsp + 124]
    mov [rsi + 16], eax
    mov eax, [rsp + 128]
    mov [rsi + 20], eax
    mov eax, [rsp + 76]
    mov [rsi + 24], eax
    mov rcx, rbx
    mov rdx, [rsp + 64]
    mov r8d, 1
    lea r9, [rsi + 8]
    call [rip + api_create_reference]
    mov rax, [rip + request_head]
    mov [rsi], rax
    mov [rip + request_head], rsi
    GET_VSCODE 144
    PROP 144, s_commands, 152
    TEXT s_execute_provider, 160
    PROP 80, s_uri, 168
    mov rax, [rsp + 88]
    mov [rsp + 176], rax
    GET_INDEX 64, 3, 184
    VALUE_NUMBER [rsp + 72], 192
    METHOD 152, s_execute_command, 5, 160, 200
    test eax, eax
    jnz .Ldispatch_unlink
    xor edx, edx
    xor r8d, r8d
    lea r9, [rip + request_success]
    mov rcx, rbx
    mov [rsp + 32], rsi
    lea rax, [rsp + 208]
    mov [rsp + 40], rax
    call [rip + api_create_function]
    test eax, eax
    jnz .Ldispatch_unlink
    xor edx, edx
    xor r8d, r8d
    lea r9, [rip + request_failure]
    mov rcx, rbx
    mov [rsp + 32], rsi
    lea rax, [rsp + 216]
    mov [rsp + 40], rax
    call [rip + api_create_function]
    test eax, eax
    jnz .Ldispatch_unlink
    METHOD 200, s_then, 2, 208, 224
    test eax, eax
    jnz .Ldispatch_unlink
    mov rax, [rsp + 224]
    jmp .Ldispatch_done
.Ldispatch_unlink:
    mov rcx, rbx
    mov rdx, rsi
    call release_request
.Ldispatch_empty:
    xor eax, eax
.Ldispatch_done:
    RETURN 256

    .seh_proc release_request
release_request:
    FRAME 64
    mov rsi, rdx
    lea rdi, [rip + request_head]
.Lunlink_next:
    mov rax, [rdi]
    test rax, rax
    jz .Lunlink_done
    cmp rax, rsi
    je .Lunlink_found
    mov rdi, rax
    jmp .Lunlink_next
.Lunlink_found:
    mov rax, [rsi]
    mov [rdi], rax
    mov rcx, rbx
    mov rdx, [rsi + 8]
    call [rip + api_delete_reference]
    call GetProcessHeap
    mov rcx, rax
    xor edx, edx
    mov r8, rsi
    call HeapFree
.Lunlink_done:
    RETURN 64

    .seh_proc request_success
request_success:
    FRAME 128
    CALLBACK_ARGS 1, 64, 72
    mov rsi, [rsp + 72]
    GET_REFERENCE [rsi + 8], 80
    mov edi, [rsi + 24]
    mov rcx, rbx
    mov rdx, rsi
    call release_request
    mov rcx, rbx
    mov rdx, [rsp + 80]
    mov r8, [rsp + 64]
    test edi, edi
    jnz .Lrequest_resolve
    call localize_items
    jmp .Lrequest_return
.Lrequest_resolve:
    call copy_import_edits
.Lrequest_return:
    RETURN 128

    .seh_proc request_failure
request_failure:
    FRAME 112
    CALLBACK_ARGS 1, 64, 72
    mov rsi, [rsp + 72]
    mov edi, [rsi + 24]
    GET_REFERENCE [rsi + 8], 80
    mov rcx, rbx
    mov rdx, rsi
    call release_request
    xor eax, eax
    test edi, edi
    jz .Lrequest_failed
    GET_INDEX 80, 5, 88
    mov rax, [rsp + 88]
.Lrequest_failed:
    RETURN 112

# The deferred import gets its edit only from the matching upstream candidate.
    .seh_proc copy_import_edits
copy_import_edits:
    FRAME 192
    mov [rsp + 64], rdx
    mov [rsp + 72], r8
    GET_INDEX 64, 5, 80
    GET_INDEX 64, 2, 88
    PROP 88, s_cancelled, 96
    mov byte ptr [rsp + 104], 0
    READ_BOOL 96, 104
    cmp byte ptr [rsp + 104], 0
    jne .Lcopy_done
    GET_INDEX 64, 0, 88
    PROP 88, s_version, 96
    READ_NUMBER 96, 108
    GET_INDEX 64, 4, 96
    READ_NUMBER 96, 112
    mov eax, [rsp + 108]
    cmp eax, [rsp + 112]
    jne .Lcopy_done
    GET_INDEX 64, 11, 96
    READ_NUMBER 96, 184
    PROP 72, s_items, 120
    test eax, eax
    jnz .Lcopy_done
    GET_INDEX 64, 6, 96
    READ_NUMBER 96, 112
    GET_INDEX 120, [rsp + 112], 128
    PROP 128, s_label, 136
    test eax, eax
    jnz .Lcopy_done
    READ_TYPE 136
    cmp eax, 6
    jne .Lcopy_plain_label
    PROP 136, s_description, 160
    PROP 136, s_label, 136
    jmp .Lcopy_label
.Lcopy_plain_label:
    mov rcx, rbx
    lea rdx, [rsp + 160]
    call [rip + api_get_undefined]
.Lcopy_label:
    GET_INDEX 64, 7, 144
    mov rcx, rbx
    mov rdx, [rsp + 136]
    mov r8, [rsp + 144]
    lea r9, [rsp + 104]
    call [rip + api_strict_equals]
    cmp byte ptr [rsp + 104], 0
    je .Lcopy_done
    GET_INDEX 64, 9, 144
    mov rcx, rbx
    mov rdx, [rsp + 160]
    mov r8, [rsp + 144]
    lea r9, [rsp + 104]
    call [rip + api_strict_equals]
    cmp byte ptr [rsp + 104], 0
    je .Lcopy_done
    PROP 128, s_kind, 136
    GET_INDEX 64, 10, 144
    mov rcx, rbx
    mov rdx, [rsp + 136]
    mov r8, [rsp + 144]
    lea r9, [rsp + 104]
    call [rip + api_strict_equals]
    cmp byte ptr [rsp + 104], 0
    je .Lcopy_done
    PROP 128, s_sort_text, 136
    GET_INDEX 64, 8, 144
    mov rcx, rbx
    mov rdx, [rsp + 136]
    mov r8, [rsp + 144]
    lea r9, [rsp + 104]
    call [rip + api_strict_equals]
    cmp byte ptr [rsp + 104], 0
    je .Lcopy_done
    test dword ptr [rsp + 184], 1
    jz .Lread_chosen_doc
    PROP 128, s_additional_edits, 136
    SET_PROP 80, s_additional_edits, 136
.Lread_chosen_doc:
    PROP 128, s_documentation, 152
    READ_TYPE 152
    cmp eax, 4
    je .Luse_import_doc
    cmp eax, 6
    jne .Lcopy_done
.Luse_import_doc:
    mov rcx, rbx
    mov rdx, [rsp + 152]
    mov r8d, eax
    call try_existing_chinese
    test rax, rax
    jz .Lmaybe_translate_chosen
    mov [rsp + 176], rax
    SET_PROP 80, s_documentation, 176
    jmp .Lcopy_done
.Lmaybe_translate_chosen:
    test dword ptr [rsp + 184], 2
    jz .Lcopy_done
    GET_INDEX 64, 2, 88
    mov rcx, rbx
    mov rdx, [rsp + 152]
    mov r8, [rsp + 88]
    mov r9, [rsp + 80]
    call translate_existing
    jmp .Lcopy_return
.Lcopy_done:
    mov rax, [rsp + 80]
.Lcopy_return:
    RETURN 192

# Convert the zero-resolved upstream list into the visible native list.
# The original item objects are already fresh public-command results.
    .seh_proc localize_items
localize_items:
    FRAME 3968
    mov qword ptr [rsp + 312], 0    # editor query, valid for this callback only
    mov [rsp + 64], rdx
    mov [rsp + 72], r8
    GET_INDEX 64, 2, 88
    PROP 88, s_cancelled, 96
    mov byte ptr [rsp + 104], 0
    READ_BOOL 96, 104
    cmp byte ptr [rsp + 104], 0
    jne .Litems_empty
    GET_INDEX 64, 0, 80
    PROP 80, s_version, 96
    READ_NUMBER 96, 104
    GET_INDEX 64, 4, 96
    READ_NUMBER 96, 108
    mov eax, [rsp + 104]
    cmp eax, [rsp + 108]
    jne .Litems_empty
    PROP 72, s_items, 112
    test eax, eax
    jnz .Litems_empty
    mov rcx, rbx
    mov rdx, [rsp + 112]
    lea r8, [rsp + 184]
    call [rip + api_get_array_length]
    test eax, eax
    jnz .Litems_empty
    cmp dword ptr [rsp + 184], 0
    je .Litems_empty
    GET_VSCODE 136
    PROP 136, s_markdown_string, 144
    PROP 136, s_workspace, 128
    TEXT s_editor_suggest, 160
    mov rax, [rsp + 80]
    mov [rsp + 168], rax
    METHOD 128, s_configuration, 2, 160, 152
    mov dword ptr [rsp + 188], 0
    test eax, eax
    jnz .Lquery_receiver
    TEXT s_show_users, 160
    METHOD 152, s_get, 1, 160, 176
    READ_BOOL 176, 188
    cmp byte ptr [rsp + 188], 1
    jne .Lquery_receiver
    lea rsi, [rip + suggestions_settings]
.Lsetting_next:
    cmp byte ptr [rsi], 0
    je .Lquery_receiver
    mov rcx, rbx
    mov rdx, rsi
    mov r8, -1
    lea r9, [rsp + 160]
    call [rip + api_create_string_utf8]
    METHOD 152, s_get, 1, 160, 176
    mov byte ptr [rsp + 196], 1
    READ_BOOL 176, 196
    cmp byte ptr [rsp + 196], 0
    jne .Lsetting_true
.Lskip_setting:
    lodsb
    test al, al
    jnz .Lskip_setting
    jmp .Lsetting_next
.Lsetting_true:
    mov byte ptr [rsp + 188], 0

.Lquery_receiver:
    # The index starts from the current in-memory TextDocument version.
    # QualifiedName at 384 holds a canonical prefix, length, and context flag.
    mov qword ptr [rsp + 512], 0
    GET_INDEX 64, 1, 160
    mov rcx, rbx
    mov rdx, [rsp + 80]
    mov r8, [rsp + 160]
    mov r9d, [rsp + 104]
    lea rax, [rsp + 384]
    mov [rsp + 32], rax
    call editor_query
    mov [rsp + 312], rax

    TEXT s_chinese_label, 344
    VALUE_NUMBER 25, 352         # CompletionItemKind.User
    mov rcx, rbx
    lea rdx, [rsp + 264]
    call [rip + api_get_undefined]
    NEW_ARRAY 0, 120
    mov rax, [rip + cloud_model_ref]
    mov [rsp + 368], rax
    xor r15d, r15d
    xor r14d, r14d
    mov byte ptr [rsp + 196], 0
.Litem_next:
    cmp r15d, [rsp + 184]
    jae .Litems_finish
    GET_INDEX 112, r15d, 200
    PROP 200, s_label, 208
    test eax, eax
    jnz .Litem_skip
    READ_TYPE 208
    mov qword ptr [rsp + 216], 0
    cmp eax, 6
    jne .Lsimple_label
    mov rax, [rsp + 208]
    mov [rsp + 216], rax
    PROP 216, s_label, 208
.Lsimple_label:
    mov rcx, rbx
    mov rdx, [rsp + 208]
    lea r8, [rsp + 1536]
    mov r9d, 1024
    lea rax, [rsp + 232]
    mov [rsp + 32], rax
    call [rip + api_get_value_string_utf8]
    test eax, eax
    jnz .Litem_skip
    PROP 200, s_kind, 224
    mov dword ptr [rsp + 332], 0
    READ_NUMBER 224, 332
    mov r12d, [rsp + 332]
    cmp r12d, 26
    jbe .Lknown_kind
    xor r12d, r12d
.Lknown_kind:
    mov r13d, r12d
    inc r13d
    mov qword ptr [rsp + 336], 0
    cmp qword ptr [rsp + 232], 1023
    jae .Ldefault_match
    mov rcx, rbx
    mov rdx, [rsp + 312]
    mov r8, [rsp + 144]
    lea r9, [rsp + 1536]
    mov rax, [rsp + 232]
    mov [rsp + 32], rax
    mov [rsp + 40], r12d
    call editor_documentation
    mov [rsp + 336], rax
    test rax, rax
    jnz .Lmake_item
    mov ecx, [rsp + 512]
    test ecx, ecx
    jz .Lunqualified
    cmp r12d, 13
    je .Lunqualified
    cmp r12d, 14
    je .Lunqualified
    cmp r12d, 16
    je .Lunqualified
    lea rsi, [rsp + 384]
    lea rdi, [rsp + 2560]
    rep movsb
    mov ecx, [rsp + 232]
    lea rsi, [rsp + 1536]
    rep movsb
    lea rcx, [rsp + 2560]
    mov edx, [rsp + 512]
    add rdx, [rsp + 232]
    call lookup_key
    test rax, rax
    jz .Lunqualified
    movzx eax, word ptr [rax + 18]
    test eax, eax
    jnz .Lmatch_found
.Lunqualified:
    lea rcx, [rsp + 1536]
    mov rdx, [rsp + 232]
    call lookup_key
    test rax, rax
    jz .Ldefault_match
    cmp r12d, 13
    je .Lkeyword_match
    cmp r12d, 8
    je .Lmodule_match
    cmp r12d, 1
    je .Lmember_match
    cmp dword ptr [rsp + 516], 0
    jne .Ldefault_match
    cmp r12d, 2
    je .Lsymbol_match
    cmp r12d, 3
    je .Lsymbol_match
    cmp r12d, 6
    jne .Ldefault_match
.Lsymbol_match:
    movzx eax, word ptr [rax + 12]
    jmp .Lmatch_found
.Lkeyword_match:
    movzx eax, word ptr [rax + 10]
    jmp .Lmatch_found
.Lmodule_match:
    movzx eax, word ptr [rax + 16]
    jmp .Lmatch_found
.Lmember_match:
    movzx eax, word ptr [rax + 14]
.Lmatch_found:
    test eax, eax
    jz .Ldefault_match
    mov r13d, eax
    jmp .Lmake_item
.Ldefault_match:
    cmp byte ptr [rsp + 188], 0
    jne .Lmake_item
    cmp qword ptr [rsp + 368], 0
    je .Litem_skip
    mov eax, r12d
    call doc_capable_kind
    test eax, eax
    jz .Litem_skip

.Lmake_item:
    # Save deferred import data while the source label and sort are untouched.
    mov dword ptr [rsp + 360], 0
    PROP 200, s_detail, 256
    READ_TYPE 256
    cmp eax, 4                   # napi_string
    jne .Lapply_document
    mov rcx, rbx
    mov rdx, [rsp + 256]
    lea r8, [rsp + 2560]
    mov r9d, 256
    lea rax, [rsp + 280]
    mov [rsp + 32], rax
    call [rip + api_get_value_string_utf8]
    lea rcx, [rsp + 2560]
    mov rdx, [rsp + 280]
    call python_completion_is_import_detail
    test al, al
    jz .Lapply_document
.Lmaybe_import:
    PROP 200, s_additional_edits, 256
    READ_TYPE 256
    cmp eax, 6
    je .Lapply_document
    or dword ptr [rsp + 360], 1
    mov byte ptr [rsp + 196], 1

.Lapply_document:
    mov rax, [rsp + 336]
    test rax, rax
    jz .Lupstream_document
    mov [rsp + 240], rax
    mov rax, [rsp + 264]
    mov [rsp + 376], rax
    jmp .Ldocument_ready
.Lupstream_document:
    PROP 200, s_documentation, 376
    READ_TYPE 376
    cmp eax, 4
    je .Lcheck_upstream_doc
    cmp eax, 6
    jne .Ldictionary_doc
.Lcheck_upstream_doc:
    mov rcx, rbx
    mov rdx, [rsp + 376]
    mov r8d, eax
    call try_existing_chinese
    test rax, rax
    jz .Ldictionary_doc
    mov [rsp + 240], rax
    jmp .Ldocument_ready
.Ldictionary_doc:
    cmp qword ptr [rsp + 368], 0
    je .Loffline_doc
    cmp r13d, 28
    ja .Loffline_doc
    mov eax, r12d
    call doc_capable_kind
    test eax, eax
    jz .Loffline_doc
    or dword ptr [rsp + 360], 2
.Loffline_doc:
    lea rax, [rip + markdown_cache]
    mov rdx, [rax + r13 * 8]
    test rdx, rdx
    jz .Lcreate_document
    GET_REFERENCE rdx, 240
    jmp .Ldocument_ready
.Lcreate_document:
    lea rax, [rip + document_table]
    mov edx, [rax + r13 * 4]
    lea rax, [rip + catalog_strings]
    add rdx, rax
    mov rcx, rbx
    mov r8, -1
    lea r9, [rsp + 256]
    call [rip + api_create_string_utf8]
    mov rcx, rbx
    mov rdx, [rsp + 144]
    mov r8d, 1
    lea r9, [rsp + 256]
    lea rax, [rsp + 240]
    mov [rsp + 32], rax
    call [rip + api_new_instance]
    test eax, eax
    jnz .Litem_skip
    mov rcx, rbx
    mov rdx, [rsp + 240]
    mov r8d, 1
    lea rax, [rip + markdown_cache]
    lea r9, [rax + r13 * 8]
    call [rip + api_create_reference]
.Ldocument_ready:
    cmp dword ptr [rsp + 360], 0
    je .Litem_document_ready
    NEW_ARRAY 13, 272
    GET_INDEX 64, 0, 256
    SET_INDEX 272, 0, 256
    GET_INDEX 64, 1, 256
    SET_INDEX 272, 1, 256
    GET_INDEX 64, 3, 256
    SET_INDEX 272, 3, 256
    GET_INDEX 64, 4, 256
    SET_INDEX 272, 4, 256
    VALUE_NUMBER r15d, 256
    SET_INDEX 272, 6, 256
    SET_INDEX 272, 7, 208
    PROP 200, s_sort_text, 256
    SET_INDEX 272, 8, 256
    mov rax, [rsp + 264]
    mov [rsp + 256], rax
    cmp qword ptr [rsp + 216], 0
    je .Lsave_origin
    PROP 216, s_description, 256
.Lsave_origin:
    SET_INDEX 272, 9, 256
    SET_INDEX 272, 10, 224
    VALUE_NUMBER [rsp + 360], 256
    SET_INDEX 272, 11, 256
    SET_INDEX 272, 12, 376
    SET_PROP 200, s_lazy_state, 272
.Litem_document_ready:
    SET_PROP 200, s_documentation, 240
    NEW_OBJECT 248
    cmp byte ptr [rsp + 188], 0
    je .Lapply_original_name
    SET_PROP 200, s_kind, 352
    SET_PROP 200, s_detail, 264
    PROP 200, s_insert_text, 256
    READ_TYPE 256
    test eax, eax
    jnz .Lkeep_insert
    SET_PROP 200, s_insert_text, 208
.Lkeep_insert:
    PROP 200, s_filter_text, 256
    READ_TYPE 256
    test eax, eax
    jnz .Lkeep_filter
    SET_PROP 200, s_filter_text, 208
.Lkeep_filter:
    PROP 200, s_sort_text, 256
    READ_TYPE 256
    test eax, eax
    jnz .Lkeep_sort
    SET_PROP 200, s_sort_text, 208
.Lkeep_sort:
    cmp qword ptr [rsp + 232], 1023
    jae .Lapply_original_name
    lea rax, [rip + category_table]
    mov ecx, [rax + r12 * 4]
    lea rsi, [rip + catalog_strings]
    add rsi, rcx
    lea rdi, [rsp + 2560]
    xor edx, edx
.Lcategory_text:
    lodsb
    test al, al
    jz .Lcategory_name
    stosb
    inc edx
    jmp .Lcategory_text
.Lcategory_name:
    mov ecx, [rsp + 232]
    add edx, ecx
    mov r8d, edx
    lea rsi, [rsp + 1536]
    rep movsb
    mov rcx, rbx
    lea rdx, [rsp + 2560]
    lea r9, [rsp + 256]
    call [rip + api_create_string_utf8]
    SET_PROP 248, s_label, 256
    jmp .Litem_description
.Lapply_original_name:
    SET_PROP 248, s_label, 208
.Litem_description:
    cmp qword ptr [rsp + 216], 0
    je .Lset_chinese_label
    PROP 216, s_detail, 256
    SET_PROP 248, s_detail, 256
.Lset_chinese_label:
    SET_PROP 248, s_description, 344
    SET_PROP 200, s_label, 248
    SET_INDEX 120, r14d, 200
    inc r14d
.Litem_skip:
    inc r15d
    jmp .Litem_next

.Litems_finish:
    SET_PROP 72, s_items, 120
    cmp byte ptr [rsp + 196], 0
    je .Litems_result
    mov rcx, rbx
    mov edx, 1
    lea r8, [rsp + 256]
    call [rip + api_get_boolean]
    SET_PROP 72, s_incomplete, 256
.Litems_result:
    mov rax, [rsp + 72]
    jmp .Litems_done
.Litems_empty:
    xor eax, eax
.Litems_done:
    mov rsi, rax
    mov rcx, [rsp + 312]
    call editor_release_query
    mov rax, rsi
    RETURN 3968

lookup_key:
    mov r8d, 2166136261
    xor r9d, r9d
.Lkey_byte:
    cmp r9, rdx
    jae .Lkey_ready
    movzx eax, byte ptr [rcx + r9]
    inc r9
    xor r8d, eax
    imul r8d, r8d, 16777619
    jmp .Lkey_byte
.Lkey_ready:
    jmp catalog_find

doc_capable_kind:
    cmp eax, 9
    jbe .Ldoc_capable
    cmp eax, 12
    je .Ldoc_capable
    sub eax, 19
    cmp eax, 5
    jbe .Ldoc_capable
    xor eax, eax
    ret
.Ldoc_capable:
    mov eax, 1
    ret

    .seh_proc try_existing_chinese
try_existing_chinese:
    FRAME 2160
    mov [rsp + 72], rdx
    cmp r8d, 4
    je .Lexisting_text
    cmp r8d, 6
    jne .Lexisting_empty
    PROP 72, s_value, 72
    test eax, eax
    jnz .Lexisting_empty
.Lexisting_text:
    mov rcx, rbx
    mov rdx, [rsp + 72]
    lea r8, [rsp + 104]
    mov r9d, 2048
    lea rax, [rsp + 80]
    mov [rsp + 32], rax
    call [rip + api_get_value_string_utf8]
    test eax, eax
    jnz .Lexisting_empty
    mov rdx, [rsp + 80]
    cmp rdx, 2047
    jae .Lexisting_empty
    lea rcx, [rsp + 104]
    call python_completion_chinese_documentation
    test al, al
    jz .Lexisting_empty
    GET_VSCODE 80
    PROP 80, s_markdown_string, 88
    mov rcx, rbx
    mov rdx, [rsp + 88]
    mov r8d, 1
    lea r9, [rsp + 72]
    lea rax, [rsp + 96]
    mov [rsp + 32], rax
    call [rip + api_new_instance]
    test eax, eax
    jnz .Lexisting_empty
    mov rax, [rsp + 96]
    jmp .Lexisting_done
.Lexisting_empty:
    xor eax, eax
.Lexisting_done:
    RETURN 2160

    .seh_proc translate_existing
translate_existing:
    FRAME 4224
    mov [rsp + 64], rdx
    mov [rsp + 72], r8
    mov [rsp + 80], r9
    cmp qword ptr [rip + cloud_model_ref], 0
    je .Ltranslation_fallback
    READ_TYPE 64
    cmp eax, 4
    je .Ltranslation_text
    cmp eax, 6
    jne .Ltranslation_fallback
    PROP 64, s_value, 64
    test eax, eax
    jnz .Ltranslation_fallback
.Ltranslation_text:
    mov rcx, rbx
    mov rdx, [rsp + 64]
    lea r8, [rsp + 112]
    mov r9d, 4096
    lea rax, [rsp + 88]
    mov [rsp + 32], rax
    call [rip + api_get_value_string_utf8]
    test eax, eax
    jnz .Ltranslation_fallback
    mov rdx, [rsp + 88]
    cmp rdx, 4095
    jae .Ltranslation_fallback
    lea rcx, [rsp + 112]
    call python_completion_english_prose
    test eax, eax
    jz .Ltranslation_fallback
    movzx ecx, ax
    shr eax, 16
    sub eax, ecx
    mov r8d, eax
    lea rdx, [rsp + rcx + 112]
    mov rcx, rbx
    lea r9, [rsp + 96]
    call [rip + api_create_string_utf8]
    test eax, eax
    jnz .Ltranslation_fallback
    mov rcx, rbx
    mov rdx, [rsp + 96]
    mov r8, [rsp + 72]
    mov r9, [rsp + 80]
    call translate_cloud
    test rax, rax
    jnz .Ltranslation_done
.Ltranslation_fallback:
    mov rax, [rsp + 80]
.Ltranslation_done:
    RETURN 4224

.bss
.balign 8
request_head: .space 8
markdown_cache: .space 2888     # IDs 0–360

.section .rdata,"dr"
s_items: .asciz "items"
s_label: .asciz "label"
s_kind: .asciz "kind"
s_version: .asciz "version"
s_cancelled: .asciz "isCancellationRequested"
s_trigger_character: .asciz "triggerCharacter"
s_line: .asciz "line"
s_character: .asciz "character"
s_uri: .asciz "uri"
s_commands: .asciz "commands"
s_execute_command: .asciz "executeCommand"
s_execute_provider: .asciz "vscode.executeCompletionItemProvider"
s_then: .asciz "then"
s_sort_text: .asciz "sortText"
s_additional_edits: .asciz "additionalTextEdits"
s_lazy_state: .asciz "$pythonCompletionZh"
s_markdown_string: .asciz "MarkdownString"
s_workspace: .asciz "workspace"
s_editor_suggest: .asciz "editor.suggest"
s_configuration: .asciz "getConfiguration"
s_get: .asciz "get"
s_show_users: .asciz "showUsers"
s_chinese_label: .asciz "中文说明"
s_detail: .asciz "detail"
s_documentation: .asciz "documentation"
s_insert_text: .asciz "insertText"
s_filter_text: .asciz "filterText"
s_description: .asciz "description"
s_incomplete: .asciz "isIncomplete"
s_value: .asciz "value"

suggestions_settings:
    .asciz "showMethods", "showFunctions", "showConstructors", "showFields", "showVariables"
    .asciz "showClasses", "showStructs", "showInterfaces", "showModules", "showProperties"
    .asciz "showEvents", "showOperators", "showUnits", "showValues", "showConstants"
    .asciz "showEnums", "showEnumMembers", "showKeywords", "showWords", "showColors"
    .asciz "showFiles", "showReferences", "showFolders", "showTypeParameters", "showSnippets", "showIssues"
    .byte 0
