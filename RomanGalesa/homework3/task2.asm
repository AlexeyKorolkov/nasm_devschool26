default rel
global _start

%include "RomanGalesa/con_io.inc"

section .data
    numbers dq 1, 2, 3, 5, 0, 6, 3, 1
    num_size equ 8
    length equ ($ - numbers) / num_size

    result_msg db "Maximum: ", 0
    newline db 10, 0

section .bss
    output resb 21
    result resq 1

section .text

_start:
    mov rdi, numbers
    mov rsi, length
    call max

    jc .exit_error

    mov [result], rax

    mov rdi, result_msg
    call print
    cmp rax, 0
    jne .exit_error

    mov rdi, [result]
    mov rsi, output
    call int_to_str

    test rax, rax
    jz .exit_error

    mov rdi, rax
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


; @brief поиск максимального значения в массиве
; @param RDI указатель на массив
; @param RSI длина массива
; @return RAX наибольшее значение (CF = 1 при ошибке)
max:
    array_ptr equ -8
    array_length equ -16
    max_value equ -24
    index equ -32

    push rbp
    mov rbp, rsp
    sub rsp, 32

    test rdi, rdi
    jz .max_error

    test rsi, rsi
    jz .max_error

    mov [rbp + array_ptr], rdi
    mov [rbp + array_length], rsi

    mov rax, [rdi]
    mov [rbp + max_value], rax

    mov rax, [rbp + array_length]
    dec rax
    mov [rbp + index], rax

.condition:
    cmp qword [rbp + index], 0
    je .max_done

    mov rcx, [rbp + index]
    mov rdx, [rbp + array_ptr]
    mov rax, [rdx + rcx * num_size]

    cmp rax, [rbp + max_value]
    jle .next

    mov [rbp + max_value], rax

.next:
    dec qword [rbp + index]
    jmp .condition

.max_done:
    mov rax, [rbp + max_value]
    clc
    jmp .max_exit

.max_error:
    xor rax, rax
    stc

.max_exit:
    mov rsp, rbp
    pop rbp
    ret