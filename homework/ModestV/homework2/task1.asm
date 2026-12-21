; Linux x86-64. Вывод в stdout без libc.
global _start
default rel

%define SYS_WRITE 1
%define SYS_EXIT 60
%define STDOUT 1
%define EINTR 4

section .rodata
    message db "Hello world", 10
    message_length equ $ - message

section .text
_start:
    lea rsi, [message]          ; Адрес ещё не записанной части строки
    mov edx, message_length      ; Число оставшихся байтов
    mov edi, STDOUT

.write:
    mov eax, SYS_WRITE
    syscall
    cmp rax, -EINTR
    je .write                    ; Сигнал прервал вызов до записи байтов
    test rax, rax
    jle .error                   ; Ошибка или запись без продвижения
    add rsi, rax
    sub rdx, rax
    jnz .write                   ; Продолжить после частичной записи

    xor edi, edi
    jmp .exit
.error:
    mov edi, 1
.exit:
    mov eax, SYS_EXIT
    syscall
