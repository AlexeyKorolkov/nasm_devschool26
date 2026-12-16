global _start                       ; делаем метку _start видимой извне

section .data                       ; секция данных
    message db "Hello world!", 10   ; строка для вывода на консоль
    length equ $ - message          ; количество байтов строки для вывода

section .text                       ; секция кода
_start:                             ; точка входа в программу
    mov rax, 1                      ; 1 - номер системного вызова функции write
    mov rdi, 1                      ; 1 - дескриптор файла стандартного вызова stdout
    mov rsi, message                ; адрес строки для вывода
    mov rdx, length                 ; количество байтов
    syscall                         ; выполнен системный вызов write

    mov rax, 60                     ; 60 - номер системного вызова exit
    mov rdi, 0                      ; код возврата 0 - успешное завершение процесса
    syscall                         ; выполнен системный вызов exit
