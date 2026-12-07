section .data
    err_open db 27, "[31mОшибка при открытии файла", 27, "[0m", 10
    err_open_len equ $ - err_open
    err_write db 27, "[31mОшибка при записи в файл", 27, "[0m", 10
    err_write_len equ $ - err_write

    message db "Hello World!"
    length equ $ - message
    filename db "result.txt", 0 ; имя файла под вывод (с нулевым байтом)

section .text
global _start
_start:
    mov rax, 2 ; вызов системной функции open
    mov rdi, filename

    ; флаги O_WRONLY, O_CREAT, O_TRUNC - открыть только записи, 
    ;создать и обнулить при надобности 
    mov rsi, 577 
    mov rdx, 0644o ; права доступа
    syscall
    
    cmp rax, 0 ; проверка на ошибку при открытии
    jl .error_open

    mov r12, rax ; Сохраняем дескриптор
    mov rax, 1
    mov rdi, r12
    mov rsi, message
    mov rdx, length
    syscall ; пишем

    cmp rax, 0 ; проверка на ошибку при записи
    jl .error_write

    mov rax, 3 ; закрытие файла
    mov rdi, r12
    syscall

    mov rax, 60
    xor rdi, rdi  ; код возврата 0
    syscall

.error_open:
    mov rax, 1
    mov rdi, 2 ; выбор stderr для вывода ошибки в него
    mov rsi, err_open
    mov rdx, err_open_len
    syscall 

    mov rax, 60
    mov rdi, 1 ; Аварийный выход
    syscall

.error_write:
    mov rax, 1
    mov rdi, 2
    mov rsi, err_write
    mov rdx, err_write_len
    syscall

    mov rax, 60
    mov rdi, 1; Аварийный выход
    syscall