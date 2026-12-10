global _start

section .data
    message db "Hello world!", 10   ; строка в консоль
    length equ $ - message
    errormessage db 27, "[31m", "ERROR: ", 27, "[0m"       ; ошибка
    errlength equ $ - errormessage
    filename db "HeWo", 0

section .text
_start:
    mov rax, 2                      ; 1 - номер системного вызова open
    mov rdi, filename
    mov rsi, 01101o
    mov rdx, 0644o
    syscall

    mov r8, rax                     ; сохраним дискриптор файлика

    mov r9, rax
    cmp r9, 0
    jl .error

    mov rax, 1                      ; 1 - номер системного вызова write
    mov rdi, r8                     ; дескриптор файла
    mov rsi, message
    mov rdx, length
    syscall

    mov r9, rax                     ; сохраним сколько смогли записать

    mov rax, 3                      ; закрываем файлик
    mov rdi, r8
    syscall

    cmp r9, length                  ; сравниваем длины
    jne .error                       ; если не все записано - не успешный успех

    mov rax, 60
    mov rdi, 0                      ; возвращаем Успех успешный
    syscall

.error:
    mov rax, 1                      ; 1 - номер системного вызова write
    mov rdi, 2                      ; 2 - дескриптор файла stderr
    mov rsi, errormessage
    mov rdx, errlength
    syscall

    mov rax, 1
    mov rdi, r9
    syscall