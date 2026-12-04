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

    cmp rax, 0          ; проверка на ошибку
    jl  error

    mov rax, 60
    mov rdi, 0          ; код возврата 0
    syscall

error:
    mov rax, 60
    mov rdi, 1          ; код возврата 1
    syscall
    