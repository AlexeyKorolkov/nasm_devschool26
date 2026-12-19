%include "con_io.inc"

global _start

section .data

    prompt_first  db "Введите первое число: ", 0
    prompt_second db "Введите второе число: ", 0
    msg_result    db "Результат: ", 0

section .bss

    result_str resb 21

section .text

_start:
    print prompt_first
    read
    mov  rdi, rax
    call str_to_int
    mov  rbx, rax

    print prompt_second
    read
    mov  rdi, rax
    call str_to_int

    add  rax, rbx

    mov  rdi, rax
    mov  rsi, result_str
    call int_to_str

    print msg_result
    print result_str
    print newline

    mov  rax, 60
    xor  rdi, rdi
    syscall