%include "../con_io.inc"

global _start
section .data
    numbers  dq 1, 2, 3, 5, 0, 6, 3, -1
    num_size equ 8
    length   equ ($ - numbers) / num_size
    msg_result db "Наибольшее число: ", 0
    err_empty  db "Ошибка: массив пуст", 0

section .bss
    buffer resb NUM_SIZE

section .text
_start:
    mov rdi, numbers
    mov rsi, length
    call max
    jc .fail
    mov rdi, rax
    mov rsi, buffer
    call int_to_str
    mov rbx, rax
    mov rdi, msg_result
    call print
    jc .fail
    mov rdi, rbx
    call print
    jc .fail
    mov rdi, newline
    call print
    jc .fail
    mov rax, 60         ; exit
    xor rdi, rdi
    syscall
.fail:
    mov rax, 60
    mov rdi, 1          ; код ошибки
    syscall

; max(rdi - массив, rsi - длина) -> rax = наибольшее значение
max:
.max equ -8
.i   equ -16
    push rbp
    mov rbp, rsp
    sub rsp, 16
    test rsi, rsi
    jle .empty
    mov rax, [rdi]
    mov [rbp + .max], rax           ; по умолчанию - первый элемент
    mov [rbp + .i], rsi
    jmp .condition
.while:
    dec qword [rbp + .i]
    mov rcx, [rbp + .i]
    mov rax, [rdi + rcx * num_size]
    cmp rax, [rbp + .max]
    jle .condition                  ; сравнение знаковое
    mov [rbp + .max], rax
.condition:
    cmp qword [rbp + .i], 1
    jg .while
    mov rax, [rbp + .max]
    clc
    leave
    ret
.empty:
    mov rdi, err_empty
    call print_error
    leave
    ret
