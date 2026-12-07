global _start
section .data
    message db "Hello world!", 10
    length  equ $ - message

section .text
_start:
    mov rsi, message
    mov rdx, length
.write:
    mov rax, 1          ; write
    mov rdi, 1          ; stdout
    syscall
    cmp rax, -4         ; прервано сигналом (EINTR) - повторяем
    je .write
    cmp rax, 0
    jle .error          ; ошибка записи
    add rsi, rax        ; записано не всё - дописываем остаток
    sub rdx, rax
    jnz .write

    mov rax, 60         ; exit
    xor rdi, rdi        ; код возврата 0 (в примере rdi не задавался и оставался 1)
    syscall
.error:
    mov rax, 60
    mov rdi, 1          ; код возврата 1
    syscall
