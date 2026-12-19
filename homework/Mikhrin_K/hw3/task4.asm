%include "con_io.inc"

global _start

section .data

    prompt     db "Введите строку: ", 0
    msg_result db "Результат: ", 0

section .text

_start:
    print prompt
    read
    mov  rbx, rax
    mov  rdi, rax
    mov  rsi, rdx
    call reverse

    print msg_result
    print rbx
    print newline

    mov  rax, 60
    xor  rdi, rdi
    syscall

reverse:
    push rbp
    mov  rbp, rsp
    sub  rsp, 16

    %define left_pos  qword [rbp-8]
    %define right_pos qword [rbp-16]

    mov  left_pos, 0
    mov  rax, rsi
    dec  rax
    mov  right_pos, rax

.loop:
    mov  rax, left_pos
    cmp  rax, right_pos
    jge  .done

    mov  rcx, left_pos
    mov  rdx, right_pos
    mov  al, [rdi + rcx]
    mov  r8b, [rdi + rdx]
    mov  [rdi + rcx], r8b
    mov  [rdi + rdx], al

    inc  left_pos
    dec  right_pos
    jmp  .loop

.done:
    leave
    ret