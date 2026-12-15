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
    mov rdi, filename               ; название файла
    mov rsi, 01101o                 ; выставим флаги O_WRONLY | O_CREAT | O_TRUNC
    mov rdx, 0644o                  ; права доступа
    syscall

    mov r8, rax                     ; сохраним дискриптор файлика

    mov r9, rax                     ; запишем выданный номер ошибки
    cmp r9, 0                       ; проверяем ошибка ли
    jl .error                       ; если да переходим в секцию и пропускаем запись далее

    mov rax, 1                      ; 1 - номер системного вызова write
    mov rdi, r8                     ; дескриптор файла
    mov rsi, message                ; указатель на сообщение
    mov rdx, length                 ; длина сообщения
    syscall

    mov r9, rax                     ; сохраним сколько смогли записать

    mov rax, 3                      ; закрываем файлик
    mov rdi, r8
    syscall

    cmp r9, length                  ; сравниваем длины
    jne .error                      ; если не все записано - не успешный успех переходим в ошибку

    mov rax, 60                     ; код вызова exit
    mov rdi, 0                      ; возвращаем Успех успешный
    syscall

.error:
    mov rax, 1                      ; 1 - номер системного вызова write
    mov rdi, 2                      ; 2 - дескриптор файла stderr
    mov rsi, errormessage           ; указатель на сообщение об ошибке
    mov rdx, errlength              ; длина сообщения
    syscall

    mov rax, 60                     ; код вызова exit
    mov rdi, r9                     ; выходим с кодом ошибки
    syscall