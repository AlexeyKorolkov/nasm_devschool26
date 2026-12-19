%include "con_io.inc"                      ; библиотека ввода-вывода

section .rodata                            ; только чтение
msg_first  db "Введите первое число: ", 0   ; приглашение 1
msg_second db "Введите второе число: ", 0   ; приглашение 2
msg_res    db "Результат: ", 0              ; текст перед суммой
err_read   db "Ошибка чтения строки", 0     ; ошибка read
err_conv   db "Ошибка преобразования строки в число", 0  ; ошибка str_to_int
err_sum    db "Ошибка: переполнение при сложении", 0     ; ошибка сложения

section .bss                               ; неинициализированные данные
buf1    resb 136                           ; буфер 1-й строки (>= 129)
buf2    resb 136                           ; буфер 2-й строки (>= 129)
val1    resq 1                             ; 1 число
val2    resq 1                             ; 2 число
num_buf resb 32                            ; буфер суммы (>= 21)

section .text                              ; код
global _start                              ; точка входа

_start:
        push    rbp                        ; сохранить rbp
        mov     rbp, rsp                   ; новый кадр
        sub     rsp, 16                    ; место под локальные
%define s_sum qword [rbp-8]                ; локальная: сумма

        PRINT   msg_first                  ; "Введите первое число: "
        READ    buf1                       ; читаем строку в buf1
        test    rax, rax                   ; успех?
        jnz     .err_read                  ; нет - ошибка чтения
        STR_TO_INT buf1, val1              ; buf1 -> val1
        test    rax, rax                   ; успех?
        jnz     .err_conv                  ; нет - ошибка преобразования

        PRINT   msg_second                 ; "Введите второе число: "
        READ    buf2                       ; читаем строку в buf2
        test    rax, rax                   ; успех?
        jnz     .err_read                  ; нет - ошибка чтения
        STR_TO_INT buf2, val2              ; buf2 -> val2
        test    rax, rax                   ; успех?
        jnz     .err_conv                  ; нет - ошибка преобразования

        mov     rax, [rel val1]            ; rax = val1
        add     rax, [rel val2]            ; rax = val1 + val2
        jo      .err_sum                   ; знаковое переполнение
        mov     s_sum, rax                 ; сохранить сумму

        PRINT   msg_res                    ; Результат"
        INT_TO_STR s_sum, num_buf          ; сумма -> строка
        PRINT   num_buf                    ; вывести число
        PRINT   `\n`                       ; перевод строки
        EXIT    0                          ; успех

.err_read:                                 ; ошибка read
        PRINT_ERR err_read                 ; сообщение красным
        EXIT    10                         ; код 10

.err_conv:                                 ; ошибка str_to_int
        PRINT_ERR err_conv                 ; сообщение красным
        EXIT    20                         ; код 20

.err_sum:                                  ; ошибка сложения
        PRINT_ERR err_sum                  ; сообщение красным
        EXIT    30                         ; код 30