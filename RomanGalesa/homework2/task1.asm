global _start

section .rodata; строка не меняется, перенёс в .rodata
    message db "Hello world!", 10
    length equ $ - message

section .text
_start:
    mov rdi, 1
    mov rsi, message
    mov rdx, length

.write_loop: ; цикл на случай, если write запишет не все байты за раз
    mov rax, 1; обновляем номер сисколла, т.к. syscall затирает rax
    syscall

    cmp rax, 0 ; проверяем результат write (<= 0 — ошибка или 0 байт)
    jle .error

    add rsi, rax ; сдвигаем адрес и уменьшаем счётчик оставшихся байт
    sub rdx, rax
    jnz .write_loop

    mov rax, 60
    mov rdi, 0 ; явно задаём код возврата 0 (была 1 из-за stdout)
    syscall

.error: ; выход с кодом ошибки при сбое write
    mov rax, 60
    mov rdi, 1
    syscall