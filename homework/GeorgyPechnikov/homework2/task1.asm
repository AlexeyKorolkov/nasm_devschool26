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

    mov rax, 60
    mov rdi, 0 ; иначе программа завершится с кодом "1"
    syscall
