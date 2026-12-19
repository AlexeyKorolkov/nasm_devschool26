%include "con_io.inc"                      ; библиотека ввода-вывода

section .rodata                            ; только чтение
msg_prompt db "Введите строку: ", 0         ; приглашение ко вводу
msg_res    db "Результат: ", 0              ; текст перед результатом
err_read   db "Ошибка чтения строки", 0     ; ошибка read

section .bss                              ; неинициализированные данные
buf     resb 136                           ; буфер строки (>= 129)

section .text                             ; код
global _start                             ; точка входа

reverse:                                   ; reverse(rdi=строка) -> rax: 0/-1
        push    rbp                        ; сохранить rbp
        mov     rbp, rsp                   ; новый кадр
        sub     rsp, 16                    ; место под локальные
%define rv_left  qword [rbp-8]             ; локальная: левый указатель
%define rv_right qword [rbp-16]            ; локальная: правый указатель
        test    rdi, rdi                   ; нулевой указатель?
        jz      .bad                       ; да - ошибка
        xor     rcx, rcx                   ; rcx = длина = 0
.len:   cmp     byte [rdi + rcx], 0         ; конец строки?
        je      .len_done                  ; да - длина в rcx
        inc     rcx                        ; rcx++
        jmp     .len                       ; следующая итерация
.len_done:                                 ; длина посчитана
        test    rcx, rcx                   ; пустая строка?
        jz      .ok                        ; да - нечего менять
        mov     rv_left, rdi               ; left = начало
        lea     rax, [rdi + rcx - 1]       ; rax = str + len - 1
        mov     rv_right, rax              ; right = конец
.loop:  mov     rax, rv_left               ; rax = left
        mov     rcx, rv_right              ; rcx = right
        cmp     rax, rcx                   ; left >= right?
        jge     .ok                        ; да - встреча, конец
        movzx   r8, byte [rax]             ; r8 = *left
        movzx   r9, byte [rcx]             ; r9 = *right
        mov     [rax], r9b                 ; *left = *right
        mov     [rcx], r8b                 ; *right = старый *left
        inc     rv_left                    ; left++
        dec     rv_right                   ; right--
        jmp     .loop                      ; следующая пара
.ok:    xor     rax, rax                   ; код 0 - успех
        jmp     .ret                       ; выход
.bad:   mov     rax, -1                    ; код -1 - ошибка
.ret:   leave                              ; разобрать кадр
        ret                                ; возврат

_start:
        push    rbp                        ; сохранить rbp
        mov     rbp, rsp                   ; новый кадр
        PRINT   msg_prompt                 ; "Введите строку: "
        READ    buf                        ; читаем строку в buf
        test    rax, rax                   ; успех?
        jnz     .err_read                  ; нет - ошибка чтения
        lea     rdi, [rel buf]             ; rdi = адрес строки
        call    reverse                    ; разворот на месте
        test    rax, rax                   ; успех?
        jnz     .err_read                  ; нет - ошибка (редко)
        PRINT   msg_res                    ; "Результат"
        PRINT   buf                        ; вывести строку
        PRINT   `\n`                       ; перевод строки
        EXIT    0                          ; успех

.err_read:                                 ; ошибка read
        PRINT_ERR err_read                 ; сообщение красным
        EXIT    10                         ; код 10