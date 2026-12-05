global _start

section .rodata; it isn`t error, but use .rodata better then we not change data
    message db "Hello World!", 10
    length equ $ - message
section .text
_start:
    mov rax, 1
    mov rdi, 1
    mov rsi, message
    mov rdx, length
    syscall

    mov rax, 60 ; In past version RDI = 1; sys_call with non zero exit code means that program unsuccesfully finished
    xor rdi, rdi; Call sys_exit with exit code 0 (success) in RDI
    syscall