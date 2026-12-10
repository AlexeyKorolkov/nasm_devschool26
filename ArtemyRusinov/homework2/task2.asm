global _start

section .data
    filename db "output.txt", 0
    message  db "Hello world", 10
    msglen   equ $ - message

    err_open  db 27, "[31mError: cannot open file", 10, 27, "[0m"
    err_open_len  equ $ - err_open
    err_write db 27, "[31mError: cannot write to file", 10, 27, "[0m"
    err_write_len equ $ - err_write

section .text
_start:
    mov rax, 2
    mov rdi, filename
    mov rsi, 577
    mov rdx, 0o644
    syscall

    cmp rax, 0
    jl  open_error

    mov r8, rax

    mov rax, 1
    mov rdi, r8
    mov rsi, message
    mov rdx, msglen
    syscall

    cmp rax, 0
    jl  write_error

    mov rax, 3
    mov rdi, r8
    syscall

    mov rax, 60
    mov rdi, 0
    syscall

open_error:
    mov rax, 1
    mov rdi, 1
    mov rsi, err_open
    mov rdx, err_open_len
    syscall
    mov rax, 60
    mov rdi, 1
    syscall

write_error:
    mov rax, 1
    mov rdi, 1
    mov rsi, err_write
    mov rdx, err_write_len
    syscall
    mov rax, 60
    mov rdi, 1
    syscall
    