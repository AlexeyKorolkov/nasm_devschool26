global _start

section .rodata
    filename db "output.txt", 0
    message db "Hello world", 10
    length equ $ - message

    red db 27, "[31m"
    reset db 27, "[0m"
    error_msg db "Error: file operation failed", 10
    error_len equ $ - error_msg

section .text
_start:
    mov rax, 2 ; sys_open
    mov rdi, filename
    mov rsi, 577 ; O_WRONLY (1) | O_CREAT (64) | O_TRUNC (512)
    mov rdx, 420 ; права 0644 в десятичной системе
    syscall

    test rax, rax ; если вернулось отрицательное число — файл не открылся
    js .error

    mov rdi, rax ; сохраняем полученный файловый дескриптор
    mov rax, 1 ; sys_write
    mov rsi, message
    mov rdx, length
    syscall

    cmp rax, length ; проверяем, что записались все байты
    jne .write_error

    mov rax, 3 ; sys_close
    syscall

    test rax, rax
    js .error

    mov rax, 60
    mov rdi, 0
    syscall

.write_error:
    mov rax, 3 ; закрываем файл перед выходом с ошибкой (fd уже в rdi)
    syscall

.error:
    mov rax, 1 ; пишем в stderr (fd = 2)
    mov rdi, 2
    mov rsi, red
    mov rdx, 5
    syscall

    mov rax, 1
    mov rdi, 2
    mov rsi, error_msg
    mov rdx, error_len
    syscall

    mov rax, 1
    mov rdi, 2
    mov rsi, reset
    mov rdx, 4
    syscall

    mov rax, 60
    mov rdi, 1
    syscall
    
    