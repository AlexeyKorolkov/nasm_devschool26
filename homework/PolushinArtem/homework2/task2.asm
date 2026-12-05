global _start

section .data
    message   db "Hello world", 10
    length    equ $ - message

    e_open  db 0x1B, "[31m", "Error: cannot open file",  27, "[0m", 10
    e_open_length equ $ - e_open

    e_write db 0x1B, "[31m", "Error: cannot write to file", 27, "[0m", 10
    e_write_length equ $ - e_write

section .text
_start:
    mov rax, 2
    mov rdi, [rsp + 16]           ; файл для записи
    mov rsi, 0x241                ; O_WRONLY|O_CREAT|O_TRUNC
    mov rdx, 0o644                ; разрешения
    syscall
    
    test rax, rax
    js  .err_open                 ; sf = 1, ошибка при открытии
    mov rbx, rax                  ; файловый дескриптор

    mov rax, 1
    mov rdi, rbx
    mov rsi, message
    mov rdx, length
    syscall

    test rax, rax
    js  .err_write                ; sf = 1, ошибка при записи

    mov rax, 3
    mov rdi, rbx
    syscall

    mov rax, 60
    mov edi, 0
    syscall

.err_open:
    mov rsi, e_open
    mov rdx, e_open_length
    jmp .err

.err_write:
    mov rsi, e_write
    mov rdx, e_write_length

.err:
    mov rax, 1
    mov rdi, 2
    syscall

    mov rax, 60
    mov rdi, 1
    syscall