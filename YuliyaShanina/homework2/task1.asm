global _start				; делаем метку global _start видимой извне

section .data				; секция данных
    message db "Hello world!", 10	; строка для вывода на консоль
    length  equ $ - message		; длина строки

section .text				; объявление секции кода
_start:					; точка входа в программу
    mov rax, 1				; 1 - номер системного вызова write
    mov rdi, 1				; 1 - дескриптор файла стандартного вызова stdout
    mov rsi, message			; адрес строки для вывода
    mov rdx, length			; количество байт
    syscall				; выполняем системный вызов write

    cmp rax, 0				; сравниваем возвращенное значение с 0
    jl .error				; если rax < 0 — ошибка

    mov rax, 60				; 60 - номер системного вызова exit
    mov rdi, 0				; код возврата 0 (успех)
    syscall				; выполняем системный вызов exit

.error:
    mov rax, 60				; 60 - системный вызов exit
    mov rdi, 1				; код возврата 1 (ошибка)
    syscall
