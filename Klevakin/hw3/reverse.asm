%include "con_io.inc"

section .data
prompt: db "Строка: "                             ; приглашение для ввода
prompt_len equ $ - prompt                         ; длина приглашения
msg_res: db "Результат: "                         ; текст перед результатом
msg_res_len equ $ - msg_res                       ; длина текста
newline: db 10                                    ; символ перевода строки
newline_len equ $ - newline                       ; его длина (1 байт)

section .bss
buf: resb MAX_INPUT                               ; буфер ввода строки (128 байт)

section .text
global _start

_start:
    PRINT prompt, prompt_len                      ; вывести «Строка: »
    READ buf                                      ; прочитать строку в buf
    test rax, rax                                 ; ошибка чтения?
    js .exit_err                                  ; да — выйти
    mov r12, rax                                  ; сохранить длину строки в r12

    lea rdi, [buf]                                ; rdi = адрес строки
    call reverse_string                           ; развернуть строку на месте

    PRINT msg_res, msg_res_len                    ; вывести «Результат: »

    mov rdx, r12                                  ; rdx = длина строки (не изменилась)
    PRINT buf, rdx                                ; вывести развёрнутую строку
    PRINT newline, newline_len                    ; перевести строку

    mov rax, 60                                   ; syscall exit
    xor rdi, rdi                                  ; код возврата = 0
    syscall                                       ; завершить программу

.exit_err:
    mov rax, 60                                   ; syscall exit
    mov rdi, 1                                    ; код возврата = 1
    syscall                                       ; завершить программу

reverse_string:
    push rbp                                      ; стековый фрейм
    mov rbp, rsp                                  ; установить rbp
    sub rsp, 16                                   ; локальные: [rbp-8], [rbp-16]

    mov [rbp-8], rdi                              ; сохранить адрес строки
    mov rsi, rdi                                  ; rsi = указатель для обхода
    xor rcx, rcx                                  ; rcx = индекс = 0

.find_end:
    cmp byte [rsi + rcx], 0                       ; это нуль-терминатор?
    je .end_found                                 ; да — конец строки найден
    inc rcx                                       ; перейти к следующему байту
    jmp .find_end                                 ; продолжить поиск

.end_found:
    test rcx, rcx                                 ; строка пустая?
    jz .done                                      ; да — разворачивать нечего
    dec rcx                                       ; rcx = индекс последнего символа

    xor rdx, rdx                                  ; rdx = левый индекс = 0
    mov r8, rcx                                   ; r8 = правый индекс = последний

.swap_loop:
    cmp rdx, r8                                   ; левый >= правый?
    jge .done                                     ; да — все пары обменены

    mov al, [rsi + rdx]                           ; al = левый символ
    mov r9b, [rsi + r8]                           ; r9b = правый символ
    mov [rsi + rdx], r9b                          ; левый = правый
    mov [rsi + r8], al                            ; правый = левый

    inc rdx                                       ; сдвинуть левый вправо
    dec r8                                        ; сдвинуть правый влево
    jmp .swap_loop                                ; повторить обмен

.done:
    leave
    ret