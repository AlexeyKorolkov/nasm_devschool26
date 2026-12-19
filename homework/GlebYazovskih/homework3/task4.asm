%include "../con_io.inc"

global _start

section .data
    msg_input db "Введите строку: ", 0
    msg_result db "Результат: ", 0
    newline db 10, 0

section .text

_start:
    ; Приглашение для ввода
    IO_PRINT msg_input

    ; Читаем строку с клавиатуры (вернется адрес в rax и длина в rdx)
    call read

    ; Передаём адрес и длину в reverse
    mov rdi, rax
    mov rsi, rdx
    call reverse

    ; Вывод результата (строка перевернулась прямо в буфере line_buf)
    IO_PRINT msg_result
    IO_PRINT line_buf
    IO_PRINT newline

    ; Завершение программы
    mov eax, 60
    xor edi, edi
    syscall


; Разворот строки на месте (двумя указателями с краев к центру)
; RDI - адрес строки
; RSI - длина строки

%define left_idx qword [rbp - 8]        ; индекс левого символа (идет вперед)
%define right_idx qword [rbp - 16]      ; индекс правого символа (идет назад)

reverse:
    push rbp
    mov rbp, rsp
    sub rsp, 16                         ; выделяем в стеке место под 2 индекса

    mov left_idx, 0                     ; левый индекс ставим в самое начало (0)
    mov rax, rsi                        ; берем длину строки
    dec rax                             ; индекс последнего символа = длина - 1
    mov right_idx, rax                  ; правый индекс ставим в конец

.loop:
    mov rax, left_idx
    cmp rax, right_idx                  ; если левый индекс догнал или перегнал правый
    jge .done                           ; значит, всё уже перевернули - выходим

    mov rcx, left_idx                   ; загружаем левый индекс в регистр
    mov rdx, right_idx                  ; загружаем правый индекс в регистр

    mov al, [rdi + rcx]                 ; берем символ слева
    mov r8b, [rdi + rdx]                ; берем символ справа

    mov [rdi + rcx], r8b                ; кладем правый символ на левое место
    mov [rdi + rdx], al                 ; кладем левый символ на правое место

    inc left_idx                        ; сдвигаем левый индекс вправо
    dec right_idx                       ; сдвигаем правый индекс влево

    jmp .loop                           ; повторяем для следующей пары символов

.done:
    leave                               ; освобождаем стек
    ret
