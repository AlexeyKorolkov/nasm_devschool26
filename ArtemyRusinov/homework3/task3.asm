%include "con_io.inc"

section .data
    msg1 db "Введите первое число: ", 0
    msg2 db "Введите второе число: ", 0
    msg3 db "Результат: ", 0
    newline db 10, 0

section .bss
    buf1 resb 129
    buf2 resb 129
    buf_res resb 32

section .text
global _start

_start:
    mov rdi, msg1
    call print

    mov rdi, buf1
    call read

    mov rdi, buf1
    call str_to_int
    push rax

    mov rdi, msg2
    call print

    mov rdi, buf2
    call read

    mov rdi, buf2
    call str_to_int

    pop rcx
    add rax, rcx

    mov rdi, rax
    mov rsi, buf_res
    call int_to_str

    mov rdi, msg3
    call print

    mov rdi, buf_res
    call print

    mov rdi, newline
    call print

    mov rax, SYS_EXIT
    xor rdi, rdi
    syscall
