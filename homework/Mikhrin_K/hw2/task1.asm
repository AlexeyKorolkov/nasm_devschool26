global _start

section .data
    msg: db "Hello, world!", 10
    msg_len equ $ - msg

    err_write: db "Error: write failed", 10
    err_write_len equ $ - err_write

section .text
_start:
    mov rax, 1
    mov rdi, 1
    mov rsi, msg
    mov rdx, msg_len
    syscall

    cmp rax, msg_len
    jne .write_error

    mov rax, 60
    mov rdi, 0
    syscall

.write_error:
    mov rax, 1
    mov rdi, 2
    mov rsi, err_write
    mov rdx, err_write_len
    syscall

    mov rax, 60
    mov rdi, 1
    syscall