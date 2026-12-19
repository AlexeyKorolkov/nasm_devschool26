%ifndef CON_IO_INC
%define CON_IO_INC

section .data
    _err_write db 27, '[31m', 'Error: console output failed', 27, '[0m', 10
    _err_write_len equ $ - _err_write
    _err_read db 27, '[31m', 'Error: console input failed', 27, '[0m', 10
    _err_read_len equ $ - _err_read
    _err_long db 27, '[31m', 'Error: input exceeds 128 characters', 27, '[0m', 10
    _err_long_len equ $ - _err_long
    _err_number db 27, '[31m', 'Error: invalid signed integer', 27, '[0m', 10
    _err_number_len equ $ - _err_number
    _err_range db 27, '[31m', 'Error: signed integer out of range', 27, '[0m', 10
    _err_range_len equ $ - _err_range

section .text

_fatal:
    push rbp
    mov rbp, rsp
    mov r8, [rbp + 16]
    mov r9, [rbp + 24]

.loop:
    test r9, r9
    jz .exit
    mov eax, 1
    mov edi, 2
    mov rsi, r8
    mov rdx, r9
    syscall
    cmp rax, -4
    je .loop
    test rax, rax
    jle .exit
    add r8, rax
    sub r9, rax
    jmp .loop

.exit:
    mov eax, 60
    mov edi, 1
    syscall

print:
    push rbp
    mov rbp, rsp
    mov r8, [rbp + 16]
    mov r9, [rbp + 24]

.loop:
    test r9, r9
    jz .done
    mov eax, 1
    mov edi, 1
    mov rsi, r8
    mov rdx, r9
    syscall
    cmp rax, -4
    je .loop
    test rax, rax
    jle .error
    add r8, rax
    sub r9, rax
    jmp .loop

.done:
    xor eax, eax
    mov rsp, rbp
    pop rbp
    ret

.error:
    push qword _err_write_len
    mov rax, _err_write
    push rax
    call _fatal

read:
    push rbp
    mov rbp, rsp
    sub rsp, 16
    mov r8, [rbp + 16]
    mov r9, [rbp + 24]
    xor r10d, r10d
    test r9, r9
    jz .error
    cmp r9, 128
    ja .error

.next_char:
    xor eax, eax
    xor edi, edi
    lea rsi, [rbp - 1]
    mov edx, 1
    syscall
    cmp rax, -4
    je .next_char
    test rax, rax
    js .error
    jz .finished
    mov al, [rbp - 1]
    cmp al, 10
    je .finished
    cmp r10, r9
    jae .too_long
    mov [r8 + r10], al
    inc r10
    jmp .next_char

.finished:
    mov byte [r8 + r10], 0
    mov rax, r10
    mov rsp, rbp
    pop rbp
    ret

.error:
    push qword _err_read_len
    mov rax, _err_read
    push rax
    call _fatal

.too_long:
    push qword _err_long_len
    mov rax, _err_long
    push rax
    call _fatal

str_to_int:
    push rbp
    mov rbp, rsp
    mov r8, [rbp + 16]
    mov r9, [rbp + 24]
    xor r10d, r10d
    xor r11d, r11d
    xor eax, eax
    test r9, r9
    jz .invalid
    mov dl, [r8]
    cmp dl, '-'
    jne .check_plus
    mov r11d, 1
    inc r10
    jmp .check_digit_exists

.check_plus:
    cmp dl, '+'
    jne .loop
    inc r10

.check_digit_exists:
    cmp r10, r9
    jae .invalid

.loop:
    cmp r10, r9
    jae .done
    movzx edx, byte [r8 + r10]
    cmp edx, '0'
    jb .invalid
    cmp edx, '9'
    ja .invalid
    sub edx, '0'
    imul rax, rax, 10
    jo .range
    sub rax, rdx
    jo .range
    inc r10
    jmp .loop

.done:
    test r11d, r11d
    jnz .return
    neg rax
    jo .range

.return:
    mov rsp, rbp
    pop rbp
    ret

.invalid:
    push qword _err_number_len
    mov rax, _err_number
    push rax
    call _fatal

.range:
    push qword _err_range_len
    mov rax, _err_range
    push rax
    call _fatal

int_to_str:
    push rbp
    mov rbp, rsp
    sub rsp, 48
    mov rax, [rbp + 16]
    mov r8, [rbp + 24]
    xor r9d, r9d
    test rax, rax
    jns .digits
    mov r9d, 1
    neg rax

.digits:
    xor r10d, r10d
    mov ecx, 10

.divide:
    xor edx, edx
    div rcx
    add dl, '0'
    mov [rbp + r10 - 32], dl
    inc r10
    test rax, rax
    jnz .divide
    test r9d, r9d
    jz .copy
    mov byte [rbp + r10 - 32], '-'
    inc r10

.copy:
    xor r11d, r11d

.copy_loop:
    dec r10
    mov dl, [rbp + r10 - 32]
    mov [r8 + r11], dl
    inc r11
    test r10, r10
    jnz .copy_loop
    mov byte [r8 + r11], 0
    mov rax, r11
    mov rsp, rbp
    pop rbp
    ret

%endif