global _start

section .rodata
    message db "Hello World!", 10
    length equ $ - message

    filename db "message.txt", 0

    errorOpenMes db 27, "[31mcan't create/open file", 27, "[0m", 10
    lenOpenError equ $ - errorOpenMes

    errorWriteMes db 27, "[31mcan't write file", 27, "[0m", 10
    lenWriteError equ $ - errorWriteMes

    errorCloseMes db 27, "[31mcan't close file", 27, "[0m", 10
    lenCloseError equ $ - errorCloseMes

section .text
_start:
    mov rax, 2
    mov rdi, filename
    mov rsi, 1 | 64 | 1024; write only && if file not exist - create && insert in back
    mov rdx, 0o644
    syscall;open or create file "message.txt"

    cmp rax, 0
    jnge .makeOpenEr ;if rax < 0 was error

    mov rdi, rax; in rax - file descriptor
    mov rax, 1
    mov rsi, message
    mov rdx, length
    syscall;write length byte on message in file

    cmp rax, 0
    jnge .makeWriteEr ;if rax < 0 was error

    mov rax, 3
    syscall; close file descriptor

    cmp rax, 0
    jnge .makeCloseEr ;if rax < 0 was error

    xor rdi, rdi
    jmp .exit

.makeCloseEr:
    mov rsi, errorCloseMes
    mov rdx, lenCloseError
    jmp .printError

.makeWriteEr:
    mov rax, 3
    syscall; close file descriptor

    mov rsi, errorWriteMes
    mov rdx, lenWriteError
    jmp .printError

.makeOpenEr:
    mov rsi, errorOpenMes
    mov rdx, lenOpenError

.printError:
    mov rax, 1
    mov rdi, 2; stderr
    syscall
    mov rdi, 1

.exit:
    mov rax, 60
    syscall