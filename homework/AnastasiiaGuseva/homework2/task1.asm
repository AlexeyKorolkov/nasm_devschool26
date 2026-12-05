global _start

section .data
    message db "Hello world", 10
    length equ $ - message

section .text
_start:
    mov rax, 1        ; write
    mov rdi, 1        ; stdout
    mov rsi, message
    mov rdx, length
    syscall

    cmp rax, length    ; rax - length
    jne error          ; if ZF = 0 (если не установлен флаг нуля)

    mov rax, 60       ; exit
    mov rdi, 0        ; success
    syscall

error:
    mov rax, 60
    mov rdi, 1        ; error
    syscall