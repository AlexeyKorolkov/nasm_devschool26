%include "con_io.inc"

global _start

section .data

    prompt     db "Введите строку: ", 0    ; приглашение для ввода
    msg_result db "Результат: ", 0         ; заголовок вывода

section .text

_start:
    print prompt                ; печатаем "Введите строку: "
    read                        ; читаем строку: rax - адрес, rdx - длина
    mov  rbx, rax               ; запоминаем адрес строки
    mov  rdi, rax               ; rdi = адрес строки
    mov  rsi, rdx               ; rsi = длина строки
    call reverse                ; переворачиваем строку

    print msg_result            ; печатаем "Результат: "
    print rbx                   ; печатаем перевёрнутую строку
    print newline               ; перевод строки

    mov  rax, 60                ; 60 - номер системного вызова exit
    xor  rdi, rdi               ; код возврата 0 - успешное завершение
    syscall

reverse:
    push rbp                    ; строим стековый фрейм
    mov  rbp, rsp
    sub  rsp, 16                ; место под две локальные переменные

    %define left_pos  qword [rbp-8]     ; индекс левого символа
    %define right_pos qword [rbp-16]    ; индекс правого символа

    mov  left_pos, 0            ; левый индекс - начало строки
    mov  rax, rsi               ; правый индекс - последний символ строки
    dec  rax
    mov  right_pos, rax

.loop:                          ; идём от краёв к середине
    mov  rax, left_pos
    cmp  rax, right_pos         ; левый дошёл до правого (или прошёл его)?
    jge  .done                  ; да - все пары уже поменяны местами

    mov  rcx, left_pos          ; rcx = индекс левого символа
    mov  rdx, right_pos         ; rdx = индекс правого символа
    mov  al, [rdi + rcx]        ; al = левый символ
    mov  r8b, [rdi + rdx]       ; r8b = правый символ
    mov  [rdi + rcx], r8b       ; правый ставим на место левого
    mov  [rdi + rdx], al        ; а левый на место правого

    inc  left_pos               ; левый индекс двигаем вправо,
    dec  right_pos              ; правый - влево
    jmp  .loop

.done:
    leave                       ; закрываем стековый фрейм
    ret
    