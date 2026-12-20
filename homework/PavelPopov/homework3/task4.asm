%include "con_io.inc"

global _start

section .rodata
    mes_greet db "Введите строку: ", 0
    mes_res db "Результат: ", 0
    newline db 10, 0

section .bss
    input resb 128

section .text
_start:
    mov rdi, mes_greet
    call print; print greeting
    jc .exit_err

    mov rdi, input
    call read ; read str
    jc .exit_err

    mov rdi, input
    call reverse_str; reverse str
    jc .exit_err

    mov rdi, mes_res
    call print ; print "Результат: "
    jc .exit_err

    mov rdi, input
    call print ; print reversed str
    jc .exit_err

    mov rdi, newline
    call print ; print '\n'
    jc .exit_err

    xor rdi, rdi
    jmp .exit

.exit_err:
    mov rdi, 1

.exit:
    mov rax, 60
    syscall

reverse_str:
    test rdi, rdi
    jz .err

    mov rsi, rdi ; begin ptr
    mov rdx, rdi ; end ptr

.find_end:
    ;while *end != '\0' ++end
    cmp byte [rdx], 0
    je .found_end
    inc rdx 
    jmp .find_end

.found_end:
    cmp rdx, rsi ; check for empty string
    je .done
    dec rdx ; last non terminate char

.swap_loop:
    cmp rsi, rdx
    jae .done

    mov al, byte [rsi]
    mov cl, byte [rdx]
    mov byte [rsi], cl
    mov byte [rdx], al

    inc rsi
    dec rdx
    jmp .swap_loop

.done:
    clc
    ret

.err:
    stc
    ret
