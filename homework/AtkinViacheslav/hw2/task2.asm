section .data
    err_open db 27, "[31mОшибка при открытии файла", 27, "[0m", 10
    err_open_len equ $ - err_open
    err_write db 27, "[31mОшибка при записи в файл", 27, "[0m", 10
    err_write_len equ $ - err_write
    message db "Hello World!", 10
    length equ $ - message
    filename db "result.txt", 0

section .text
global _start

_start:
    mov rax, 2 ; open
    mov rdi, filename
    mov rsi, 577 ; флаги
    mov rdx, 0644o ; права
    syscall
    cmp rax, 0 ; проверяем на ошибку
    jl .error_open ; прыгаем на ошибку открытия
    mov r12, rax ; сохраняем дескриптор
    mov rax, 1 ; write
    mov rdi, r12
    mov rsi, message
    mov rdx, length
    syscall
    cmp rax, 0 ; проверяем на ошибку печати
    jl .error_write ; прыгаем на ошибку печати
    mov rax, 3 ; закрыть
    mov rdi, r12
    syscall
    mov rax, 60 ; exit
    xor rdi, rdi ; вернем 0
    syscall

.error_open:
    mov rax, 1 ; write
    mov rdi, 2 ; stderr
    mov rsi, err_open
    mov rdx, err_open_len
    syscall
    jmp .exit_error

.error_write:
    mov rax, 1 ; write
    mov rdi, 2 ; stderr
    mov rsi, err_write
    mov rdx, err_write_len
    syscall

.exit_error:
    mov rax, 60 ; exit
    mov rdi, 1 ; код ошибки
    syscall