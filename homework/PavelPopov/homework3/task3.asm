%include "con_io.inc"

global _start

section .rodata
    mes_num1 db "Введите первое число: ", 0
    mes_num2 db "Введите второе число: ", 0
    mes_res db "Результат: ", 0
    mes_overflow db 27, "[31mError: sum overflow 64bit num", 27, "[0m", 10, 0
    newline db 10, 0

section .bss
    input resb 128

section .text
_start:
    mov rdi, mes_num1 ; read first qword
    call read_qword
    jc .exit_err
    mov rbx, rax ; rbx = first num

    mov rdi, mes_num2 ; read second
    call read_qword
    jc .exit_err ; rax = second num

    add rbx, rax
    jo .overflow

    mov rdi, mes_res ; print "Результат: "
    call print
    jc .exit_err

    mov rdi, rbx
    mov rsi, input
    call int_to_str ; convert int to str
    jc .exit_err

    mov rdi, input
    call print ; print num
    jc .exit_err

    mov rdi, newline
    call print ; print '\n'
    jc .exit_err

    xor rdi, rdi
    jmp .exit

.overflow:
    mov rdi, mes_overflow
    call print

.exit_err:
    mov rdi, 1

.exit:
    mov rax, 60
    syscall

read_qword:
    call print ; print greeting
    jc .err

    mov rdi, input
    call read
    jc .err

    mov rdi, input
    call str_to_int ; parse in rax
    jc .err

    clc
    ret

.err:
    stc
    ret
