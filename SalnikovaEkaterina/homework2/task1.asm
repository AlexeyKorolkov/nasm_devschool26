global _start                      ; делаем метку _start видимой извне

section .data                      ; секция данных
    message db "Hello world!", 10  ; строка для вывода на консоль
    length  equ $ - message        ; длина строки в байтах

section .text                      ; объявление секции кода
_start:                            ; точка входа в программу
    mov rax, 1                     ; 1 - номер системного вызова write
    mov rdi, 1                     ; 1 - дескриптор стандартного потока вывода stdout
    mov rsi, message               ; адрес строки для вывода
    mov rdx, length                ; количество байтов
    syscall                        ; выполняем системный вызов write

    cmp rax, length                ; записаны все байты строки?
    jne .err                       ; нет - ошибка

    xor rdi, rdi                   ; код возврата 0 (успех) Это правка в примере был вывод 1
    mov rax, 60                    ;  60 - номер системного вызова exit
    syscall                        ; выполняем системный вызов exit

.err:                              ; обработка ошибок вызова write
    mov rdi, 1                     ; 1 - дескриптор стандартного потока вывода stdout (неудача)
    mov rax, 60                    ; 60 - номер системного вызова exit
    syscall                        ; выполняем системный вызов exit
