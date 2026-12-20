%include "con_io.inc"

global _start

section .rodata
    mes_res db "Max: ", 0
    mes_err db 27, "[31mError: invalid array or length", 27, "[0m", 10, 0
    newline db 10, 0

section .data
    numbers dq 1, 2, 3, 5, 0, 6, 3, 1 ; массив
    num_size equ 8 ; размер одного числа
    length equ ($-numbers)/num_size ; длина массива

section .bss
    str_buf resb 32

section .text
_start:
    mov rdi, numbers
    mov rsi, length
    call max
    jc .bad_array

    mov rbx, rax ; rbx = max arr

    mov rdi, mes_res
    call print ; print "Max: "
    jc .exit_err

    mov rdi, rbx
    mov rsi, str_buf
    call int_to_str ; convert to string
    jc .exit_err

    mov rdi, str_buf
    call print ; print converted num
    jc .exit_err

    mov rdi, newline
    call print ; print \n
    jc .exit_err

    xor rdi, rdi
    jmp .exit

.bad_array:
    mov rdi, mes_err
    call print

.exit_err:
    mov rdi, 1

.exit:
    mov rax, 60
    syscall

    ; @brief max - поиск максимального значения в массиве
    ; @param RDI - указатель на массив
    ; @param RSI - длина массива
    ; @return RAX - наибольшее значение

max:
    push rbp
    mov rbp, rsp
    sub rsp, 32 ; for 4 var qword

    %define .arr_ptr qword [rbp - 8]
    %define .arr_len qword [rbp - 16]
    %define .max_val qword [rbp - 24]
    %define .index   qword [rbp - 32]

    test rdi, rdi ; check ptr
    jz .error
    cmp rsi, 0 ; check len
    jle .error

    mov .arr_ptr, rdi
    mov .arr_len, rsi

    mov rax, [rdi]
    mov .max_val, rax
    mov .index, 1

.loop:
    mov rcx, .index
    cmp rcx, .arr_len
    jge .done ; if index >= arr_len break;

    mov rdx, .arr_ptr
    mov rax, [rdx + rcx * 8] ; rax = arr[index]
    cmp rax, .max_val
    jle .next ; if arr[index] <= max_val continue
    mov .max_val, rax

.next:
    inc .index
    jmp .loop

.done:
    mov rax, .max_val
    clc
    jmp .exit

.error:
    xor rax, rax
    stc

.exit:
    mov rsp, rbp
    pop rbp
    ret
