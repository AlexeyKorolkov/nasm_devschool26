global _start

section .rodata; it isn`t error, but use .rodata better than we not change data
    message db "Hello World!", 10
    length equ $ - message

    errorWriteMes db 27, "[31mcan't write in stdout", 27, "[0m", 10
    lenWriteError equ $ - errorWriteMes

section .text
_start:
    mov rax, 1
    mov rdi, 1
    mov rsi, message
    mov rdx, length
    syscall; not error, but better than write error if unsuccesfully finished
    cmp rax, 0
    jnge .wasError

    xor rdi, rdi; Call sys_exit with exit code 0 (success) in RDI
    jmp .exit

.wasError:
    mov rsi, errorWriteMes
    mov rdx, lenWriteError
    mov rax, 1
    mov rdi, 2; stderr
    syscall
    mov rdi, 1

.exit:
    mov rax, 60 ; In past version RDI = 1; sys_call with non zero exit code means that program unsuccesfully finished
    syscall