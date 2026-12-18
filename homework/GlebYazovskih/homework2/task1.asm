global _start                                   ; делаем метку метку _start видимой извне

section .data                                   ; секция данных
    message db "Hello world!", 10               ; строка для вывода в консоль
    length equ $ - message                      ; длина строки для вывода в консоль

    error_message db "error:write failed!", 10  ; строка-ошибка для вывода в консоль
    error_length equ $ - error_message          ; длина строки-ошибки для вывода в консоль


section .text                                   ; объявление секции кода
_start:                                         ; точка входа в программу
    mov rax, 1                                  ; 1 - номер системного вызова функции write
    mov rdi, 1                                  ; 1 - дескриптор файла стандартного вызова stdout
    mov rsi, message                            ; адрес строки для вывод
    mov rdx, length                             ; количество байтов
    syscall                                     ; выполняем системный вызов write

    cmp rax, length                             ; проверка значения в регистре rax
    jne _write_error                            ; в случае, если rax != 1 - попадаем в блок обработки ошибки

    mov rax, 60                                 ; 60 - номер системного вызова exit
    mov rdi, 0                                  ; Записываем в rdi 0: завершение программы без ошибок
    syscall                                     ; выполняем системный вызов exit


_write_error:                                   ; точка входа в блок ошибки ввода
    mov rax, 1                                  ; 1 - номер системного вызова функции write
    mov rdi, 2                                  ; 2 - дескриптор файла вызова stderr
    mov rsi, error_message                      ; адрес строки для вывода
    mov rdx, error_length                       ; количество байтов
    syscall                                     ; выполняем системный вызов write
    mov rax, 60                                 ; 60 - номер системного вызова exit
    mov rdi, 1                                  ; Записываем в rdi 1: завершение программы с ошибкой
    syscall                                     ; выполняем системный вызов exit