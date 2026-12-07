global _start
section .data
    filename db "hello.txt", 0
    message db "Hello world", 10
    length equ $ - message
    ; 27, "[31m" - красный цвет, 27, "[0m" - сброс цвета
    err_open db 27, "[31mОшибка: не удалось открыть файл", 27, "[0m", 10
    err_open_len equ $ - err_open
    err_write db 27, "[31mОшибка: не удалось записать в файл", 27, "[0m", 10
    err_write_len equ $ - err_write
    err_close db 27, "[31mОшибка: не удалось закрыть файл", 27, "[0m", 10
    err_close_len equ $ - err_close

section .text
_start:
    mov rax, 2          ; open
    mov rdi, filename
    mov rsi, 577        ; O_WRONLY | O_CREAT | O_TRUNC
    mov rdx, 0o644      ; права rw-r--r--
    syscall
    cmp rax, 0
    jl .error_open
    mov r12, rax        ; дескриптор файла

    mov rsi, message
    mov rdx, length
.write:
    mov rax, 1          ; write
    mov rdi, r12
    syscall
    cmp rax, -4         ; прервано сигналом (EINTR) - повторяем
    je .write
    cmp rax, 0
    jle .error_write
    add rsi, rax        ; записано не всё - дописываем остаток
    sub rdx, rax
    jnz .write

    mov rax, 3          ; close
    mov rdi, r12
    syscall
    cmp rax, 0
    jl .error_close

    mov rax, 60         ; exit
    xor rdi, rdi
    syscall

.error_open:
    mov rsi, err_open
    mov rdx, err_open_len
    jmp .print_error
.error_write:
    mov rax, 3          ; закрываем файл
    mov rdi, r12
    syscall
    mov rsi, err_write
    mov rdx, err_write_len
    jmp .print_error
.error_close:
    mov rsi, err_close
    mov rdx, err_close_len
.print_error:
    mov rax, 1          ; write
    mov rdi, 2          ; stderr
    syscall
    mov rax, 60         ; exit
    mov rdi, 1          ; код ошибки
    syscall
