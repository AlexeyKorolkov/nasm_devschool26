global _start                                   ; делаем метку _start видимой извне

section .data                                   ; секция данных
    message db "Hello world!", 10               ; строка для вывода на консоль
    length equ $ - message
    error_message db "Error: write failed", 10  ; строка для вывода в поток ошибок stderr
    error_length equ $ - error_message          ; размер сообщения об ошибке

section .text                                   ; объявление секции кода
_start:                                         ; точка входа в программу
    mov rax, 1                                  ; 1 - номер системного вызова функции write
    mov rdi, 1                                  ; 1 - дескриптор файла стандартного вызова stdout
    mov rsi, message                            ; адрес строки для вывода
    mov rdx, length                             ; длина строки
    syscall                                     ; выполняем системный вызов write    
    cmp rax, length                             ; проверяем, записались ли все 13 байтов
    jne write_error                             ; если не все байты записаны - переходим в обработчик ошибок

    mov rax, 60                                 ; 60 - номер системного вызова exit
    mov rdi, 0                                  ; успешное завершение программы
    syscall                                     ; выполняем системный вызов exit

write_error:
    mov rax, 1                                  ; системный вызов write
    mov rdi, 2                                  ; выводим в stderr
    mov rsi, error_message                      ; адрес строки для вывода
    mov rdx, error_length                       ; длина строки
    syscall                                     ; выполняем системный вызов write
    mov rax, 60                                 ; 60 - номер системного вызова exit
    mov rdi, 1                                  ; завершение с ошибкой
    syscall                                     ; выполняем системный вызов exit