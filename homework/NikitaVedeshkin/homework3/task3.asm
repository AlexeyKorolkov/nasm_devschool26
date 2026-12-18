%include "con_io.inc"

global _start

section .data
    first_message db "Введите первое число: "
    first_message_length equ $ - first_message

    second_message db "Введите второе число: "
    second_message_length equ $ - second_message

    result_message db "Результат: "
    result_message_length equ $ - result_message

    newline db 10

section .bss
    input_buffer resb MAX_INPUT          ; буфер под вводимую строку
    number_buffer resb 32                ; буфер под строку с суммой

section .text
_start:
    ; Вводим первое число
    mov rdi, first_message
    mov rsi, first_message_length
    call print                           ; выводим приглашение

    mov rdi, input_buffer
    mov rsi, MAX_INPUT
    call read                            ; rax = длина введённой строки (без '\n')

    mov rdi, input_buffer
    mov rsi, rax
    call str_to_int                      ; rax = первое число

    push rax                             ; сохраняем первое число на стеке

    ; Вводим второе число
    mov rdi, second_message
    mov rsi, second_message_length
    call print

    mov rdi, input_buffer
    mov rsi, MAX_INPUT
    call read                            ; снова читаем в тот же буфер

    mov rdi, input_buffer
    mov rsi, rax
    call str_to_int                      ; rax = второе число

    ; Делаем сложение
    pop rcx                              ; rcx = первое число
    add rax, rcx                         ; rax = первое + второе

    ; Выводим результат
    push rax                             ; print испортит rax, сохраняем сумму

    mov rdi, result_message
    mov rsi, result_message_length
    call print

    pop rax                              ; возвращаем сумму

    mov rdi, rax
    mov rsi, number_buffer
    call int_to_str                      ; rax = длина строки результата

    mov rdi, number_buffer
    mov rsi, rax
    call print                           ; печатаем число

    mov rdi, newline
    mov rsi, 1
    call print                           ; перевод строки

    ; Выходим
    mov rax, SYS_EXIT
    xor rdi, rdi
    syscall