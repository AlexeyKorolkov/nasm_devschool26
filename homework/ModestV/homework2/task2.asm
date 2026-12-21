; Linux x86-64. Создание текстового файла и вывод ошибок в stderr.
global _start
default rel

%define SYS_WRITE 1
%define SYS_CLOSE 3
%define SYS_EXIT 60
%define SYS_OPENAT 257
%define AT_FDCWD -100
%define O_WRONLY 1
%define O_CREAT 64
%define O_TRUNC 512
%define STDERR 2
%define EINTR 4

section .rodata
    filename db "hello.txt", 0
    message db "Hello world", 10
    message_length equ $ - message

    open_error db 27, "[31mError: cannot open hello.txt", 27, "[0m", 10
    open_error_length equ $ - open_error
    write_error db 27, "[31mError: cannot write to hello.txt", 27, "[0m", 10
    write_error_length equ $ - write_error
    close_error db 27, "[31mError: cannot close hello.txt", 27, "[0m", 10
    close_error_length equ $ - close_error

section .text
_start:
    mov edi, AT_FDCWD                   ; Относительный путь от текущего каталога
    lea rsi, [filename]
    mov edx, O_WRONLY | O_CREAT | O_TRUNC
    mov r10d, 0o644                     ; Права нового файла с учётом umask
.open:
    mov eax, SYS_OPENAT
    syscall
    cmp rax, -EINTR
    je .open
    test rax, rax
    js .open_failed
    mov r12d, eax                       ; Сохранить дескриптор для close

    mov edi, r12d
    lea rsi, [message]
    mov edx, message_length
    call write_all
    jc .write_failed

    mov edi, r12d
    mov eax, SYS_CLOSE
    syscall                             ; На Linux close после ошибки не повторяем
    test rax, rax
    js .close_failed
    xor edi, edi
    jmp .exit

.open_failed:
    lea rsi, [open_error]
    mov edx, open_error_length
    jmp .report
.write_failed:
    mov edi, r12d
    mov eax, SYS_CLOSE
    syscall                             ; Освободить файл перед сообщением об ошибке
    lea rsi, [write_error]
    mov edx, write_error_length
    jmp .report
.close_failed:
    lea rsi, [close_error]
    mov edx, close_error_length
.report:
    mov edi, STDERR
    call write_all
    mov edi, 1
.exit:
    mov eax, SYS_EXIT
    syscall

; edi — дескриптор, rsi — данные, rdx — длина. CF=1 при ошибке.
write_all:
    mov eax, SYS_WRITE
    syscall
    cmp rax, -EINTR
    je write_all
    test rax, rax
    jle .failed
    add rsi, rax
    sub rdx, rax
    jnz write_all
    clc
    ret
.failed:
    stc
    ret
