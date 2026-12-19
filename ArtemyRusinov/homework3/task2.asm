%include "con_io.inc"

section .data
    numbers   dq 1, 2, 3, 5, 0, 6, 3, 1
    num_size  equ 8
    length    equ ($ - numbers) / num_size

    newline       db 10, 0
    err_empty     db 27, "[31mОшибка: пустой массив", 10, 27, "[0m"
    err_empty_len equ $ - err_empty

section .bss
    buffer resb 32

section .text
global _start

_start:
    mov rdi, numbers
    mov rsi, length
    call max

    mov rdi, rax
    mov rsi, buffer
    call int_to_str

    mov rdi, rax
    call print

    mov rdi, newline
    call print

    mov rax, SYS_EXIT
    xor rdi, rdi
    syscall

; @brief max - поиск максимального значения в массиве
; @param RDI - указатель на массив
; @param RSI - длина массива
; @return RAX - наибольшее значение
max:
    push rbp
    mov  rbp, rsp
    sub  rsp, 32

    array_ptr    equ -8
    array_length equ -16
    max_value    equ -24
    index        equ -32

    mov [rbp + array_ptr], rdi
    mov [rbp + array_length], rsi

    test rsi, rsi
    jz  .empty

    mov rax, [rdi]
    mov [rbp + max_value], rax
    mov qword [rbp + index], 1

.loop:
    mov rax, [rbp + index]
    cmp rax, [rbp + array_length]
    jge .done

    mov rax, [rbp + array_ptr]
    mov rcx, [rbp + index]
    mov rdx, [rax + rcx * num_size]

    cmp rdx, [rbp + max_value]
    jle .next
    mov [rbp + max_value], rdx

.next:
    add qword [rbp + index], 1
    jmp .loop

.done:
    mov rax, [rbp + max_value]
    leave
    ret

.empty:
    mov rdi, err_empty
    mov rsi, err_empty_len
    call error
