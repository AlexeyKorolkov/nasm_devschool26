global _start

section .data
    message_a db "Введите первое число: "
    message_a_len equ $ - message_a
    message_b db "Введите второе число: "
    message_b_len equ $ - message_b
    message_r db "Результат: "
    message_r_len equ $ - message_r
    endl db 10
    m_err_overflow db 27, "[31m", "ERROR: overflow on a + b", 27, "[0m", 10
    m_err_overflow_len equ $ - m_err_overflow

section .bss
    buffer resb 128
    num_buf resq 1
    len_buf resq 1

section .text
_start:
    mov rdi, message_a                      ; выводим сообщение
    mov rsi, message_a_len
    call print
    cmp rax, 0                              ; ловим если ошибка
    jle .to_error

    mov rdi, buffer                         ; пишем в буфер первое число
    mov rsi, 128
    call read
    test rax, rax
    js .to_error

    mov rdi, buffer                         ; переводим в int
    mov rsi, rax
    call str_to_int
    test rdx, rdx
    js .to_error

    mov [num_buf], rax                      ; сохраним

    mov rdi, message_b                      ; выводим сообщение
    mov rsi, message_b_len
    call print
    cmp rax, 0                              ; ловим если ошибка
    jle .to_error

    mov rdi, buffer                         ; пишем в буфер второе число
    mov rsi, 128
    call read
    test rax, rax
    js .to_error

    mov rdi, buffer                         ; переводим в int
    mov rsi, rax
    call str_to_int
    test rdx, rdx
    js .to_error

    mov rcx, [num_buf]                      ; достаем a
    add rax, rcx                            ; b + a
    jo .to_overflow                         ; чекаем overflow
    mov [num_buf], rax                      ; сохраним b + a

    mov rdi, [num_buf]                      ; переводим результат в строку
    mov rsi, buffer
    mov rdx, 128
    call int_to_str
    test rax, rax                           ; ловим ошибку
    js .to_error
    mov [len_buf], rax                        ; сохраним длину

    mov rdi, message_r                      ; выводим сообщение о ответе
    mov rsi, message_r_len
    call print
    cmp rax, 0                              ; ловим если ошибка
    jle .to_error

    mov rdi, buffer                         ; выводим ответ
    mov rsi, [len_buf]
    call print
    cmp rax, 0                              ; ловим если ошибка
    jle .to_error

    mov rdi, endl                           ; выводим перенос
    mov rsi, 1
    call print
    cmp rax, 0                              ; ловим если ошибка
    jle .to_error

    mov rdi, 0                              ; переход в успешный exit
    jmp .to_exit

.to_overflow:
    mov rax, 1                              ; тут дальше выводим сообщение об ошибке
    mov rdi, 2                              ; stderr
    mov rsi, m_err_overflow
    mov rdx, m_err_overflow_len
    syscall
.to_error:
    mov rdi, 1
.to_exit:
    mov rax, 60                             ; код exit
    syscall


%include "con_io.inc"