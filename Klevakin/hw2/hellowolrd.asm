global _start
section .data
    message db "Hello world!", 10
    length equ $ - message

section .text
_start:
    mov rax, 1
    mov rdi, 1
    mov rsi, message
    mov rdx, length
    syscall
    cmp rax, 0 ; в случае ошибки после syscall в rax будет код ошибки
    jl error ; прекращаем работу с сохранением кода ошибки

    mov rax, 60
    xor rdi, rdi ; обнуляем rdi, чтобы ошибочно не передавался код ошибки
    syscall
error:
    mov rdi, rax
    mov rax, 60 
    syscall