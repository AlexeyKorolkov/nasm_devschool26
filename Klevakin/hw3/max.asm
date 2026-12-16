%include "con_io.inc"


section .data
numbers: dq 1, 2, 3, 5, 0, 6, 3, 1                ; массив чисел
num_size: equ 8                                   ; размер одного числа в байтах
length: equ ($ - numbers) / num_size              ; длина массива

msg_result: db "Наибольшее число: "               ; текст перед результатом
msg_result_len equ $ - msg_result                 ; длина текста
newline: db 10                                    ; символ перевода строки
newline_len equ $ - newline                       ; его длина (1 байт)

section .bss
out_buf: resb 32                                  ; буфер для строкового представления числа

section .text
global _start

_start:
    lea rdi, [numbers]                            ; RDI — указатель на массив
    mov rsi, length                               ; RSI — длина массива
    call max                                      ; вызов поиска максимума; результат в RAX
    mov r12, rax                                  ; сохранить результат в r12 (PRINT затрёт RAX)

    PRINT msg_result, msg_result_len              ; вывести текст «Наибольшее число: »

    mov rdi, r12                                  ; RDI — число для преобразования в строку
    lea rsi, [out_buf]                            ; RSI — буфер-приёмник строки
    call int_to_str                               ; число -> строка; RAX = длина строки
    mov rdx, rax                                  ; RDX — длина строки (для PRINT)

    PRINT out_buf, rdx                            ; вывести строку с числом
    PRINT newline, newline_len                    ; перевести строку

    mov rax, 60                                   ; syscall exit
    xor rdi, rdi                                  ; код возврата = 0
    syscall                                       ; завершить программу

%define arr_ptr [rbp-8]                           ; адрес массива
%define arr_len [rbp-16]                          ; длина массива
%define max_val [rbp-24]                          ; текущий максимум

max:
    push rbp                                      ; стековый фрейм
    mov rbp, rsp                                  ; установить rbp
    sub rsp, 24                                   ; выделить место под 3 локальные переменные

    mov arr_ptr, rdi                              ; сохранить указатель на массив в локальную
    mov arr_len, rsi                              ; сохранить длину массива в локальную
    mov qword max_val, 0                          ; инициализировать максимум нулём

    cmp rsi, 0                                    ; длина массива <= 0?
    jle .empty                                    ; да — обработать пустой массив

    mov rdi, arr_ptr                              ; RDI = указатель на массив из локальной
    mov rax, [rdi]                                ; RAX = первый элемент (начальный максимум)
    mov max_val, rax                              ; сохранить начальный максимум в локальную
    jmp .condition                                ; переход к проверке условия

.while:
    dec rsi                                       ; уменьшаем счётчик количества элементов массива
    cmp rax, [rdi + rsi * num_size]               ; сравниваем RAX с элементом массива (с конца)
    jg .condition                                 ; если RAX > элемента, идти к условию
    mov rax, [rdi + rsi * num_size]               ; иначе сохранить большее значение в RAX
    mov max_val, rax                              ; обновить локальную переменную максимума

.condition:
    cmp rsi, 1                                    ; осталось больше 1 элемента?
    ja .while                                     ; да — выполняем цикл
    mov rax, max_val                              ; загрузить итоговый максимум в RAX
    leave                                         ; восстановить rsp/rbp
    ret

.empty:
    mov rax, max_val                              ; пустой массив -> вернуть 0
    leave                                         ; восстановить rsp/rbp
    ret