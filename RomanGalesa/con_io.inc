section .text

read:
    push rbp
    mov rbp, rsp
    sub rsp, 16

    test rdi, rdi
    jz .read_fail

    mov [rbp - 8], rdi

.read_again:
    mov rax, 0
    mov rdi, 0
    mov rsi, [rbp - 8]
    mov rdx, 128
    syscall

    test rax, rax
    jge .read_done
    cmp rax, -4
    je .read_again

.read_fail:
    mov rdi, read_error
    mov rsi, read_error_len
    call show_error
    mov rax, -1
    jmp .read_exit

.read_done:
    mov rdx, [rbp - 8]
    mov byte [rdx + rax], 0

.read_exit:
    mov rsp, rbp
    pop rbp
    ret


print:
    push rbp
    mov rbp, rsp
    sub rsp, 16

    test rdi, rdi
    jz .print_fail

    mov [rbp - 8], rdi
    xor rdx, rdx

.print_length:
    cmp byte [rdi + rdx], 0
    je .print_start
    inc rdx
    jmp .print_length

.print_start:
    mov [rbp - 16], rdx

.print_loop:
    cmp qword [rbp - 16], 0
    je .print_done

    mov rax, 1
    mov rdi, 1
    mov rsi, [rbp - 8]
    mov rdx, [rbp - 16]
    syscall

    test rax, rax
    jg .print_success
    cmp rax, -4
    je .print_loop

.print_fail:
    mov rdi, print_error
    mov rsi, print_error_len
    call show_error
    mov rax, -1
    jmp .print_exit

.print_success:
    add qword [rbp - 8], rax
    sub qword [rbp - 16], rax
    jmp .print_loop

.print_done:
    xor rax, rax

.print_exit:
    mov rsp, rbp
    pop rbp
    ret


str_to_int:
    push rbp
    mov rbp, rsp
    sub rsp, 16

    test rdi, rdi
    jz .parse_error

    xor rcx, rcx
    xor r8, r8
    xor r9, r9
    xor r10, r10

    mov al, [rdi]
    cmp al, '-'
    jne .check_plus
    mov r9, 1
    inc rdi
    jmp .parse_digits

.check_plus:
    cmp al, '+'
    jne .parse_digits
    inc rdi

.parse_digits:
    mov al, [rdi]
    cmp al, 0
    je .parse_done
    cmp al, 10
    je .check_newline_end

    cmp al, '0'
    jb .parse_error
    cmp al, '9'
    ja .parse_error

    sub al, '0'
    movzx r10, al

    imul r8, r8, 10
    jo .parse_error

    test r9, r9
    jnz .negative_digit

    add r8, r10
    jo .parse_error
    jmp .next_digit

.negative_digit:
    sub r8, r10
    jo .parse_error

.next_digit:
    inc rdi
    inc rcx
    jmp .parse_digits

.check_newline_end:
    cmp byte [rdi + 1], 0
    jne .parse_error

.parse_done:
    test rcx, rcx
    jz .parse_error

    mov rax, r8
    clc
    jmp .parse_exit

.parse_error:
    mov rdi, number_error
    mov rsi, number_error_len
    call show_error
    xor rax, rax
    stc

.parse_exit:
    mov rsp, rbp
    pop rbp
    ret


int_to_str:
    push rbp
    mov rbp, rsp
    sub rsp, 16

    test rsi, rsi
    jz .int_to_str_fail

    mov [rbp - 8], rsi
    mov rax, rdi
    mov r8, 10
    xor r9, r9

    test rax, rax
    jns .convert
    mov r9, 1
    neg rax

.convert:
    mov rsi, [rbp - 8]
    add rsi, 20
    mov byte [rsi], 0

.convert_loop:
    xor rdx, rdx
    div r8
    add dl, '0'
    dec rsi
    mov [rsi], dl
    test rax, rax
    jnz .convert_loop

    test r9, r9
    jz .convert_done
    dec rsi
    mov byte [rsi], '-'

.convert_done:
    mov rax, rsi
    jmp .int_to_str_exit

.int_to_str_fail:
    mov rdi, buffer_error
    mov rsi, buffer_error_len
    call show_error
    xor rax, rax

.int_to_str_exit:
    mov rsp, rbp
    pop rbp
    ret


show_error:
    push rbp
    mov rbp, rsp
    sub rsp, 16

    mov [rbp - 8], rdi
    mov [rbp - 16], rsi

.error_loop:
    cmp qword [rbp - 16], 0
    je .error_done

    mov rax, 1
    mov rdi, 2
    mov rsi, [rbp - 8]
    mov rdx, [rbp - 16]
    syscall

    test rax, rax
    jg .error_success
    cmp rax, -4
    je .error_loop
    jmp .error_done

.error_success:
    add qword [rbp - 8], rax
    sub qword [rbp - 16], rax
    jmp .error_loop

.error_done:
    mov rsp, rbp
    pop rbp
    ret


section .rodata
read_error db 27, "[31mError: input failed", 27, "[0m", 10
read_error_len equ $ - read_error

print_error db 27, "[31mError: output failed", 27, "[0m", 10
print_error_len equ $ - print_error

number_error db 27, "[31mError: invalid number", 27, "[0m", 10
number_error_len equ $ - number_error

buffer_error db 27, "[31mError: invalid buffer", 27, "[0m", 10
buffer_error_len equ $ - buffer_error

section .text