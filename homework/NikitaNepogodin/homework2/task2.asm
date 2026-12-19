global _start

SYS_OPEN  equ 2
SYS_WRITE equ 1
SYS_CLOSE equ 3
SYS_EXIT  equ 60

STDOUT    equ 1
STDERR    equ 2

O_WRONLY  equ 0x0001
O_CREAT   equ 0x0040
O_TRUNC   equ 0x0200

FILE_MODE equ 0644o

section .data
    message db "Hello world", 10              ; строка для записи в файл
    msg_len equ $ - message

    filename db "output.txt", 0               ; путь к файлу (0 - нуль-терминатор)

    ; ANSI: ESC [31m - красный, ESC [0m - сброс цвета
    err_open     db 27, "[31mError: cannot open file", 27, "[0m", 10
    err_open_len equ $ - err_open

    err_write     db 27, "[31mError: write failed", 27, "[0m", 10
    err_write_len equ $ - err_write

    err_close     db 27, "[31mError: close failed", 27, "[0m", 10
    err_close_len equ $ - err_close

section .text
_start:
    mov rax, SYS_OPEN                         ; номер системного вызова open
    mov rdi, filename                         ; путь к файлу
    mov rsi, O_WRONLY | O_CREAT | O_TRUNC     ; флаги открытия
    mov rdx, FILE_MODE                        ; права доступа
    syscall

    cmp rax, 0                                ; проверяем результат open
    jl  .open_error                           ; если ошибка - переходим к обработчику

    mov rbx, rax                              ; сохраняем дескриптор файла в rbx

    mov rax, SYS_WRITE                        ; номер системного вызова write
    mov rdi, rbx                              ; дескриптор файла
    mov rsi, message                          ; адрес строки для записи
    mov rdx, msg_len                          ; количество байтов
    syscall

    cmp rax, 0                                ; проверяем результат write
    jl  .write_error                          ; если ошибка - переходим к обработчику

    mov rax, SYS_CLOSE                        ; номер системного вызова close
    mov rdi, rbx                              ; дескриптор файла
    syscall

    cmp rax, 0                                ; проверяем результат close
    jl  .close_error                          ; если ошибка - переходим к обработчику

    xor rdi, rdi                              ; обнуляем rdi (код возврата 0)
    mov rax, SYS_EXIT                         ; номер системного вызова exit
    syscall

.open_error:
    mov rax, SYS_WRITE
    mov rdi, STDERR                           ; дескриптор файла стандартного вывода ошибок stderr
    mov rsi, err_open                         ; адрес сообщения об ошибке
    mov rdx, err_open_len                     ; количество байтов
    syscall

    mov rdi, 1                                ; код возврата 1 (ошибка)
    mov rax, SYS_EXIT
    syscall

.write_error:
    mov rax, SYS_WRITE
    mov rdi, STDERR                           ; дескриптор файла стандартного вывода ошибок stderr
    mov rsi, err_write                        ; адрес сообщения об ошибке
    mov rdx, err_write_len                    ; количество байтов
    syscall

    mov rax, SYS_CLOSE                        ; закрываем файл перед выходом
    mov rdi, rbx                              ; дескриптор файла
    syscall

    mov rdi, 1                                ; код возврата 1 (ошибка)
    mov rax, SYS_EXIT
    syscall

.close_error:
    mov rax, SYS_WRITE
    mov rdi, STDERR                           ; дескриптор файла стандартного вывода ошибок stderr
    mov rsi, err_close                        ; адрес сообщения об ошибке
    mov rdx, err_close_len                    ; количество байтов
    syscall

    mov rdi, 1                                ; код возврата 1 (ошибка)
    mov rax, SYS_EXIT
    syscall