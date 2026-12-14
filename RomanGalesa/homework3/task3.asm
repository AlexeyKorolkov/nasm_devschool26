default rel
global _start

%include "RomanGalesa/con_io.inc"

section .data
    prompt1 db "Enter first number: ", 0
    prompt2 db "Enter second number: ", 0
    result_msg db "Result: ", 0
    newline db 10, 0

section .rodata
    overflow_error db 27, "[31mError: integer overflow", 27, "[0m", 10
    overflow_error_len equ $ - overflow_error

section .bss
    input resb 129
    output resb 21
    number1 resq 1
    number2 resq 1

section .text

_start:
    mov rdi, prompt1
    call print
    cmp rax, 0
    jne .exit_error

    mov rdi, input
    call read
    cmp rax, 0
    jle .exit_error

    mov rdi, input
    call str_to_int
    jc .exit_error
    mov [number1], rax

    mov rdi, prompt2
    call print
    cmp rax, 0
    jne .exit_error

    mov rdi, input
    call read
    cmp rax, 0
    jle .exit_error

    mov rdi, input
    call str_to_int
    jc .exit_error
    mov [number2], rax

    mov rax, [number1]
    add rax, [number2]
    jo .overflow

    mov [number1], rax

    mov rdi, result_msg
    call print
    cmp rax, 0
    jne .exit_error

    mov rdi, [number1]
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

.overflow:
    mov rdi, overflow_error
    mov rsi, overflow_error_len
    call show_error

.exit_error:
    mov rax, 60
    mov rdi, 1
    syscall