global _start

section .data
    filename db "hello.txt", 0
    message db "Hello world", 10
    length equ $ - message
    open_error_message db 27, "[31m", "Error: cannot open file", 27, "[0m", 10
    open_error_length equ $ - open_error_message
    write_error_message db 27, "[31m", "Error: cannot write the message", 27, "[0m", 10
    write_error_length equ $ - write_error_message
    close_error_message db 27, "[31m", "Error: cannot close file", 27, "[0m", 10
    close_error_length equ $ - close_error_message

section .text
_start:
    mov rax, 2        ; open
    mov rdi, filename
    mov rsi, 577      ; O_WRONLY O_CREAT O_TRUNC
    mov rdx, 0o644    ; permissions
    syscall

    cmp rax, 0        ; rax - 0
    js open_error     ; if SF = 1 (усли установлен флаг) 
     
    mov r12, rax
    mov rdi, rax
    mov rax, 1        ; write
    mov rsi, message
    mov rdx, length
    syscall

    cmp rax, length   ; rax - length
    jne write_error   ; if ZF = 0 (если не установлен флаг нуля)

    mov rax, 3        ; close
    syscall

    cmp rax, 0        ; rax - 0
    js close_error    ; if SF = 1 (усли установлен флаг) 

    mov rax, 60       ; exit
    mov rdi, 0        ; success
    syscall

open_error:
    mov rdi, 2
    mov rax, 1
    mov rsi, open_error_message
    mov rdx, open_error_length
    syscall

    mov rax, 60       ; exit
    mov rdi, 1        ; fail
    syscall

write_error:
    mov rdi, 2
    mov rax, 1
    mov rsi, write_error_message
    mov rdx, write_error_length
    syscall

    mov rax, 3        ; close
    mov rdi, r12
    syscall

    mov rax, 60       ; exit
    mov rdi, 1        ; fail
    syscall

close_error:
    mov rdi, 2
    mov rax, 1
    mov rsi, close_error_message
    mov rdx, close_error_length
    syscall

    mov rax, 60       ; exit
    mov rdi, 1        ; fail
    syscall