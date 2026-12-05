global _start

section .data
    filename db "./message.txt", 0

    message db "Hello World!", 10
    length equ $ - message

    openfail db 0x1B, "[1;31mOpen file error!", 10
    openfail_len equ $ - openfail

    writefail db 0x1B, "[1;31mWrite file error!", 10
    writefail_len equ $ - writefail

    closefail db 0x1B, "[1;31mClose file error!", 10
    closefail_len equ $ - closefail
    
section .text

_start:
    mov rax, 2         ; открыть файл
    mov rdi, filename  ; название файла
    mov rsi, 0o102     ; флаги: O_CREAT | O_RDWR : 0o102
    mov rdx, 0o777     ; полные права доступа : 0o777
    syscall            ; выполнить системный вызов

    mov rsi, openfail
    mov rdx, openfail_len
    cmp rax, 0
    jl fail

    mov rbx, rax       ; сохранить дескриптор файла

    mov rax, 1         ; записать в поток
    mov rdi, rbx       ; дескриптор потока
    mov rsi, message   ; сообщение
    mov rdx, length    ; длина сообщения
    syscall            ; выпоннить системный вызов

    mov rsi, writefail
    mov rdx, writefail_len
    cmp rax, 0
    jl fail

    mov rax, 3         ; закрыть файл
    mov rdi, rbx       ; дескриптор файла
    syscall            ; выполнить системный вызов

    mov rsi, closefail
    mov rdx, closefail_len
    cmp rax, 0
    jl fail

    mov rax, 60        ; выход
    mov rdi, 0         ; успешное завершение программы
    syscall            ; выполнить системный вызов


fail:
    mov rax, 1
    mov rdi, 1
    syscall

    mov rax, 60
    mov rdi, 1
    syscall
