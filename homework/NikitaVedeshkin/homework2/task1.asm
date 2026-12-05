global _start

section .data
    message db "Hello world!", 10 ; строка для вывода на консоль
    length equ $ - message

section .text
_start:
    mov rax, 1                    ; 1 - номер системного вызова функции write
    mov rdi, 1                    ; 1 - дексриптор файла стандартного вызова stdout
    mov rsi, message              ; адрес строки для вывода
    mov rdx, length               ; количество байтов
    syscall                       ; выполняем системный вызов write(1, message, length)

    cmp rax, 0                    ; если rax < 0, значит произошла ошибка с write
    jl error_write                ; jl - переходит на другую метку, если rax < 0

    mov rax, 60                   ; 60 - номер системного вызова exit
    mov rdi, 0                    ; 0 - код заверешения программы с успехом
    syscall                       ; выполняем системный вызов exit(0), в примере завершали с ошибкой exit(1)

error_write:
    mov rax, 60
    mov rdi, 1
    syscall