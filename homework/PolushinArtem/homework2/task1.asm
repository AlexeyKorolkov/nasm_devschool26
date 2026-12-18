global _start                                   ; делаем метку метку _start видимой извне

section .data                                   ; секция данных
    message db "Hello world!", 10               ; строка для вывода в консоль
    length equ $ - message

section .text                                   ; объявление секции кода
_start:                                         ; точка входа в программу
    mov rax, 1                                  ; 1 - номер системного вызова функции write
    mov rdi, 1                                  ; 1 - дескриптор файла стандартного вызова stdout
    mov rsi, message                            ; адрес строки для вывод
    mov rdx, length                             ; количество байтов
    syscall                                     ; выполняем системный вызов write

    mov rax, 60                                 ; 60 - номер системного вызова exit
    mov rdi, 0                                  ; 0  - устанавливаем корректный код возврата
    syscall                                     ; выполняем системный вызов exit