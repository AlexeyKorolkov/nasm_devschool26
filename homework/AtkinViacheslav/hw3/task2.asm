%include "../con_io.inc"

global _start

section .data
    numbers    dq 1, 2, 3, 5, 0, 6, 3, 1 ; массив
    num_size   equ 8                       ; размер одного числа
    length     equ ($ - numbers) / num_size ; длина массива

    msg_result db "Результат: "
    msg_result_len equ $ - msg_result

    newline db 10

section .bss
    result_str resb 21

section .text
_start:
    mov rdi, numbers ; указатель на массив
    mov rsi, length ; длина
    call max ; максимум или -1
    cmp rax, -1
    jz .err_exit
    mov rdi, rax ; число
    mov rsi, result_str ; буфер
    call int_to_str
    mov rdi, msg_result
    mov rsi, msg_result_len
    call print
    mov rdi, result_str
    call str_len ; длина строки
    mov rsi, rax
    mov rdi, result_str
    call print
    mov rdi, newline
    mov rsi, 1
    call print
    mov rax, 60
    xor rdi, rdi
    syscall
.err_exit:
    mov rax, 60
    mov rdi, 1
    syscall

; @brief max - поиск максимального значения в массиве
; @param RDI - указатель на массив
; @param RSI - длина массива
; @return RAX - наибольшее значение или -1 при ошибке
max:
    push rbp
    mov rbp, rsp
    sub rsp, 32
    array_ptr equ -8 ; указатель на массив
    array_length equ -16 ; длина массива
    max_value equ -24 ; текущий максимум
    index equ -32 ; индекс
    test rdi, rdi ; проверка на 0
    jz .error
    test rsi, rsi ; проверка на пустой массив
    jz .error
    mov [rbp + array_ptr], rdi ; указатель на массив
    mov [rbp + array_length], rsi ; длина массива
    mov rax, [rdi] ; первый элемент — начальный максимум
    mov [rbp + max_value], rax ; текущий максимум
    mov qword [rbp + index], 1 ; индекс
.loop:
    mov rcx, [rbp + index] ; текущий индекс
    cmp rcx, [rbp + array_length] ; index < length
    jge .done
    mov rdx, [rbp + array_ptr] ; адрес массива
    mov rax, [rdx + rcx*num_size] ; очередной элемент
    cmp rax, [rbp + max_value] ; больше максимума
    jle .next
    mov [rbp + max_value], rax ; новый максимум
.next:
    inc qword [rbp + index]
    jmp .loop
.done:
    mov rax, [rbp + max_value]
    mov rsp, rbp
    pop rbp
    ret
.error:
    mov rax, -1
    mov rsp, rbp
    pop rbp
    ret