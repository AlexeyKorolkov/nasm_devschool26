global _start

section .rodata
    message db "Hello World!", 10
    length equ $ - message

    filename db "message.txt", 0

section .data
    error_message db
        
section .text
_start:
    mov rax, 2
    mov rdi, filename
    mov rsi, 1 | 64 | 1024
    syscall

    mov rax, 60
    mov rdi, 0
    syscall
