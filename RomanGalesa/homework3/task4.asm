default rel
global _start

%include "RomanGalesa/con_io.inc"

section .data
    prompt db "Enter a string: ", 0
    result_msg db "Result: ", 0
    newline db 10, 0

section .bss
    input resb 129

section .text

_start:
    mov rdi, prompt
    call print
    cmp rax, 0
    jne .exit_error

    mov rdi, input
    call read
    cmp rax, 0
    jle .exit_error

    mov rdi, input
    mov rcx, rax

    cmp byte [rdi + rcx - 1], 10
    jne .check_cr
    dec rcx

.check_cr:
    test rcx, rcx
    jz .reverse_start

    cmp byte [rdi + rcx - 1], 13
    jne .reverse_start
    dec rcx

.reverse_start:
    mov byte [rdi + rcx], 0

    mov rsi, rcx
    call reverse

    mov rdi, result_msg
    call print
    cmp rax, 0
    jne .exit_error

    mov rdi, input
    call print
    cmp rax, 0
    jne .exit_error

    mov rdi, newline
    call print
    cmp rax, 0
    jne .exit_error

    mov rax, 60
    xor rdi, rdi
    syscall

.exit_error:
    mov rax, 60
    mov rdi, 1
    syscall


; @brief разворот строки на месте
; @param RDI адрес строки
; @param RSI длина строки
reverse:
    left_ptr equ -8
    right_ptr equ -16

    push rbp
    mov rbp, rsp
    sub rsp, 16

    test rdi, rdi
    jz .reverse_done

    test rsi, rsi
    jz .reverse_done

    mov [rbp + left_ptr], rdi

    lea rax, [rdi + rsi - 1]
    mov [rbp + right_ptr], rax

.reverse_loop:
    mov rcx, [rbp + left_ptr]
    mov rdx, [rbp + right_ptr]

    cmp rcx, rdx
    jae .reverse_done

    mov al, [rcx]
    mov r8b, [rdx]

    mov [rcx], r8b
    mov [rdx], al

    inc qword [rbp + left_ptr]
    dec qword [rbp + right_ptr]

    jmp .reverse_loop

.reverse_done:
    mov rsp, rbp
    pop rbp
    ret