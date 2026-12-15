global _start

section .data
    message db "Hello world!", 10   ; строка в консоль
    length equ $ - message

section .text
_start:
    mov rax, 1                      ; 1 - номер системного вызова write
    mov rdi, 1                      ; 1 - номер дескриптор файла stdout
    mov rsi, message                ; указатель на строку
    mov rdx, length                 ; длина строки
    syscall

    cmp rax, length                 ; сравниваем длины
    je .success                     ; если все записано - успешный успех

    mov rdi, rax                    ; возвращаем ошибку
    mov rax, 60                     ; номер вызова exit
    syscall

.success:                           ; сюда прыгаем если Успешный успех
    mov rax, 60                     ; номер вызова exit
    mov rdi, 0                      ; возвращаем Успех успешный
    syscall