global _start

section .data
    mess_input db "Введите строку: "
    mess_input_len equ $ - mess_input
    mess_output db "Результат: "
    mess_output_len equ $ - mess_output
    endl db 10

section .bss
    buffer resb 128
    size resq 1

section .text
_start:
    mov rdi, mess_input                         ; выводим сообщение о вводе
    mov rsi, mess_input_len
    call print
    cmp rax, 0                                  ; ловим ошибку
    jle .to_error

    mov rdi, buffer                             ; пишем строку
    mov rsi, 128
    call read
    test rax, rax                               ; ловим ошибку
    js .to_error
    mov [size], rax                             ; запомним длину

    mov rdi, buffer                             ; переворачиваем строку
    mov rsi, [size]                             ; длина строки от ввода
    call reverse

    mov rdi, mess_output                        ; выводим сообщение об ответе
    mov rsi, mess_output_len
    call print
    cmp rax, 0                                  ; ловим ошибку
    jle .to_error

    mov rdi, buffer                             ; выводим ответ
    mov rsi, [size]
    call print
    cmp rax, 0                                  ; ловим ошибку
    jle .to_error

    mov rdi, endl                               ; выводим перенос
    mov rsi, 1
    call print
    cmp rax, 0                                  ; ловим ошибку
    jle .to_error

    mov rdi, 0                                  ; выходим с успехом
    jmp .to_exit

.to_error:
    mov rdi, 1
.to_exit:
    mov rax, 60                                 ; код exit
    syscall


; @brief  reverse - переворот переданной строки
; @param  RDI - указатель на строку
; @param  RSI - длина строки
; @return RAX - нолик 0000000000
reverse:
    push rbp
    mov rbp, rsp
    sub rsp, 0

    cmp rsi, 0                                  ; если пустая выходим
    je .reverse_return

    lea rsi, [rdi + rsi - 1]                    ; указатель на последний

.reverse_loop:
    mov al, byte [rdi]                          ; делаем swap
    mov dl, byte [rsi]
    mov byte [rdi], dl
    mov byte [rsi], al
    inc rdi                                     ; двигаем указатели
    dec rsi
    cmp rdi, rsi                                ; если не встретились продолжим
    jb .reverse_loop

.reverse_return:
    mov rax, 0
    leave
    ret
    

%include "con_io.inc"