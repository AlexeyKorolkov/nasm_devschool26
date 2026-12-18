%include "con_io.inc"

global _start

section .data
    first_message db "Введите строку: "
    first_message_length equ $ - first_message

    result_message db "Результат: "
    result_message_length equ $ - result_message

    newline db 10

section .bss
    input_buffer resb MAX_INPUT          ; буфер под вводимую строку

REVERSE_PTR_LOCAL equ -8                  ; адрес строки
REVERSE_LEN_LOCAL equ -16                 ; длина строки

section .text
_start:
    ; Вводим строку
    mov rdi, first_message
    mov rsi, first_message_length
    call print                            ; выводим приглашение

    mov rdi, input_buffer
    mov rsi, MAX_INPUT
    call read                             ; rax = длина введённой строки (без '\n')

    push rax                              ; сохраняем длину на стеке

    ; Делаем разворот строки
    mov rdi, input_buffer
    mov rsi, rax
    call reverse                          ; rax = длина

    ; Выводим результат
    mov rdi, result_message
    mov rsi, result_message_length
    call print                            ; print затрёт rax, поэтому длину берем со стека

    pop rsi                               ; rsi = длина строки
    mov rdi, input_buffer
    call print                            ; печатаем развёрнутую строку

    mov rdi, newline
    mov rsi, 1
    call print                            ; перевод строки

    ; Выходим
    mov rax, SYS_EXIT
    xor rdi, rdi
    syscall

reverse:
    push rbp
    mov rbp, rsp
    sub rsp, 16                           ; место под 2 локальные переменные

    mov [rbp + REVERSE_PTR_LOCAL], rdi    ; сохраняем адрес строки
    mov [rbp + REVERSE_LEN_LOCAL], rsi    ; сохраняем длину строки

    test rsi, rsi                         ; пустая строка?
    jz .done                              ; если да, то разворачивать нечего

    xor rcx, rcx                          ; rcx = i (левый индекс), 0
    mov rdx, rsi                          ; rdx = длина
    dec rdx                               ; rdx = j (правый индекс), len - 1

.loop:
    cmp rcx, rdx                          ; i >= j?
    jge .done                             ; если да, то дошли до середины

    mov r8, [rbp + REVERSE_PTR_LOCAL]     ; берём адрес строки из локальной
    mov r9b, [r8 + rcx]                   ; r9b = символ слева
    mov r10b, [r8 + rdx]                  ; r10b = символ справа
    mov [r8 + rcx], r10b                  ; меняем местами
    mov [r8 + rdx], r9b

    inc rcx                               ; i++
    dec rdx                               ; j--
    jmp .loop

.done:
    mov rax, [rbp + REVERSE_LEN_LOCAL]    ; возвращаем длину строки
    leave                                 ; восстанавливаем rsp и rbp
    ret