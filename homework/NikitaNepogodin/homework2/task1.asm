global _start

SYS_WRITE equ 1
SYS_EXIT  equ 60
STDOUT    equ 1
STDERR    equ 2

section .data
    message db "Hello world!", 10             ; строка для вывода на консоль
    length  equ $ - message

    ; ANSI: ESC [31m - красный, ESC [0m - сброс цвета
    err_msg     db 27, "[31mError: write failed", 27, "[0m", 10
    err_msg_len equ $ - err_msg

section .text
_start:
    mov rax, SYS_WRITE                        ; номер системного вызова write
    mov rdi, STDOUT                           ; дескриптор файла стандартного вывода stdout
    mov rsi, message                          ; адрес строки для вывода
    mov rdx, length                           ; количество байтов
    syscall

    cmp rax, 0                                ; проверяем результат write
    jl  .write_error                          ; если ошибка - переходим к обработчику

    xor rdi, rdi                              ; обнуляем rdi (код возврата 0)
    mov rax, SYS_EXIT                         ; номер системного вызова exit
    syscall

.write_error:
    mov rax, SYS_WRITE
    mov rdi, STDERR                           ; дескриптор файла стандартного вывода ошибок stderr
    mov rsi, err_msg                          ; адрес сообщения об ошибке
    mov rdx, err_msg_len                      ; количество байтов
    syscall

    mov rdi, 1                                ; код возврата 1 (ошибка)
    mov rax, SYS_EXIT
    syscall