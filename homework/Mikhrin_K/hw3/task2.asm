%include "con_io.inc"

global _start

section .data

    numbers    dq 1, 2, 3, 5, 0, 6, 3, 1
    num_size   equ 8
    array_len  equ ($-numbers)/num_size

    msg_result db "Результат: ", 0
    msg_empty  db "массив пустой - искать максимум не в чем", 0

section .bss

    result_str resb 21

section .text

_start:
    mov  rdi, numbers
    mov  rsi, array_len
    call find_max

    mov  rdi, rax
    mov  rsi, result_str
    call int_to_str

    print msg_result
    print result_str
    print newline

    mov  rax, 60
    xor  rdi, rdi
    syscall

find_max:
    push rbp
    mov  rbp, rsp
    sub  rsp, 24

    %define array_ptr qword [rbp-8]
    %define cur_max   qword [rbp-16]
    %define index     qword [rbp-24]

    cmp  rsi, 0
    jne  .not_empty
    mov  rdi, msg_empty
    call error_exit

.not_empty:
    mov  array_ptr, rdi
    mov  rax, [rdi]
    mov  cur_max, rax
    mov  index, 1

.loop:
    cmp  index, rsi
    jge  .done
    mov  rax, array_ptr
    mov  rcx, index
    mov  rdx, [rax + rcx*8]
    cmp  rdx, cur_max
    jle  .next
    mov  cur_max, rdx
.next:
    inc  index
    jmp  .loop

.done:
    mov  rax, cur_max
    leave
    ret