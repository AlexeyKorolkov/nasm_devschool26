global _start

section .data
    message db "Hello world!", 10	; строка для вывода на консоль
    length  equ $ - message		; вычисляем длину строки

section .text
_start:
    mov rax, 1          ; 1 - номер системного вызова write
    mov rdi, 1          ; 1 - дескриптор файла stdout
    lea rsi, [rel message] ; адрес строки (RIP-относительная адресация)
    mov rdx, length     ; количество байтов для вывода
    syscall		; выполняем системный вызов

    test rax, rax       ; проверяем, какое значение вернул write
    js .error           ; если отрицательное (SF=1), переходим к обработке ошибки

    mov rax, 60         ; 60 - номер системного вызова exit
    xor rdi, rdi        ; return 0 (успех)
    syscall             ; выполняем системный вызов

.error:
    mov rax, 60         ; sys_exit
    mov rdi, 1          ; return 1 (ошибка)
    syscall		; выполняем системный вызов
