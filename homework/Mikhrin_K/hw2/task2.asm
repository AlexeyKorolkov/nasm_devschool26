global _start

section .data
    filename: db "output.txt", 0
    hello: db "Hello world!", 10
    hello_len equ $ - hello

    err_open: db 27, "[31m", "Error: cannot open file", 27, "[0m", 10
    err_open_len equ $ - err_open

    err_write: db 27, "[31m", "Error: write failed", 27, "[0m", 10
    err_write_len equ $ - err_write

    err_close: db 27, "[31m", "Error: cannot close file", 27, "[0m", 10
    err_close_len equ $ - err_close

section .text
_start:
    mov rax, 2
    mov rdi, filename
    mov rsi, 0x241
    mov rdx, 0644o
    syscall

    cmp rax, 0
    jl .error_open
    mov r8, rax

    mov rax, 1
    mov rdi, r8
    mov rsi, hello
    mov rdx, hello_len
    syscall

    cmp rax, hello_len
    jne .error_write

    mov rax, 3
    mov rdi, r8
    syscall

    cmp rax, 0
    jne .error_close

    mov rax, 60
    mov rdi, 0
    syscall

.error_open:
    mov rsi, err_open
    mov rdx, err_open_len
    jmp .print_error

.error_write:
    mov rsi, err_write
    mov rdx, err_write_len
    jmp .print_error

.error_close:
    mov rsi, err_close
    mov rdx, err_close_len

.print_error:
    mov rax, 1
    mov rdi, 2
    syscall

    mov rax, 60
    mov rdi, 1
    syscall