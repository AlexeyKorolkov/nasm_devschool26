%include "con_io.inc"

section .data
prompt1: db "Первое число: "                      ; приглашение для 1-го числа
prompt1_len equ $ - prompt1                       ; длина приглашения
prompt2: db "Второе число: "                      ; приглашение для 2-го числа
prompt2_len equ $ - prompt2                       ; длина приглашения
msg_res: db "Результат: "                         ; текст перед результатом
msg_res_len equ $ - msg_res                       ; длина текста
newline: db 10                                    ; символ перевода строки
newline_len equ $ - newline                       ; его длина (1 байт)

section .bss
input_buf: resb MAX_INPUT                         ; буфер ввода строки (128 байт)
num1: resq 1                                      ; первое число (qword)
num2: resq 1                                      ; второе число (qword)
out_buf: resb 32                                  ; буфер вывода числа-строки

section .text
global _start

_start:
    PRINT prompt1, prompt1_len                    ; вывести «Первое число: »
    READ input_buf                                ; прочитать строку в input_buf
    test rax, rax                                 ; ошибка чтения (rax < 0)?
    js .exit_err                                  ; да — выйти

    STR_TO_INT input_buf, num1                    ; строка -> число; CF=1 при ошибке
    jc .exit_err                                  ; ошибка преобразования — выйти

    PRINT prompt2, prompt2_len                    ; вывести «Второе число: »
    READ input_buf                                ; прочитать вторую строку
    test rax, rax                                 ; ошибка чтения?
    js .exit_err                                  ; да — выйти

    STR_TO_INT input_buf, num2                    ; строка -> число; CF=1 при ошибке
    jc .exit_err                                  ; ошибка преобразования — выйти

    mov rax, [num1]                               ; rax = первое число
    add rax, [num2]                               ; rax = сумма
    jo .overflow_err                              ; переполнение — обработать
    mov r12, rax                                  ; сохранить сумму в r12

    PRINT msg_res, msg_res_len                    ; вывести «Результат: »

    mov rdi, r12                                  ; rdi = сумма для преобразования
    lea rsi, [out_buf]                            ; rsi = буфер-приёмник
    call int_to_str                               ; число -> строка; rax = длина
    mov rdx, rax                                  ; rdx = длина строки

    PRINT out_buf, rdx                            ; вывести строку-число
    PRINT newline, newline_len                    ; перевести строку

    mov rax, 60                                   ; syscall exit
    xor rdi, rdi                                  ; код возврата = 0
    syscall                                       ; завершить программу

.exit_err:
    mov rax, 60                                   ; syscall exit
    mov rdi, 1                                    ; код возврата = 1
    syscall                                       ; завершить программу

.overflow_err:
    lea rdi, [rel e_ovf]                          ; адрес сообщения «overflow»
    mov rsi, e_ovf_len                            ; длина сообщения
    call print_error_red                          ; вывести красным в stderr

    mov rax, 60                                   ; syscall exit
    mov rdi, 1                                    ; код возврата = 1
    syscall                                       ; завершить программу