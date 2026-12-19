%include "con_io.inc"                     ; библиотека ввода-вывода

section .data                             ; инициализированные данные
numbers dq 3, -7, 42, 0, 15, -100, 42, 9  ; массив знаковых qword
num_size equ 8                            ; размер одного элемента
length   equ ($ - numbers) / num_size     ; длина массива (считает ассемблер)

section .rodata                            ; только чтение
msg_res   db "Наибольшее число: ", 0       ; текст перед результатом
msg_empty db "Ошибка: пустой массив", 0    ; ошибка при пустом массиве

section .bss                              ; неинициализированные данные
out_val  resq 1                            ; сюда max запишет результат
num_buf  resb 32                           ; буфер под число (>= 21)

section .text                             ; код
global _start                             ; точка входа

max:
        push    rbp                        ; сохранить rbp
        mov     rbp, rsp                   ; новый кадр
        sub     rsp, 48                    ; место под локальные
%define mx_ptr   qword [rbp-8]             ; указатель на массив
%define mx_len   qword [rbp-16]            ; длина массива
%define mx_out   qword [rbp-24]            ; указатель результата
%define mx_max   qword [rbp-32]            ; текущий максимум
%define mx_i     qword [rbp-40]            ; счетчик
        test    rdi, rdi                   ; нулевой указатель на массив?
        jz      .bad                       ; да - ошибка
        test    rdx, rdx                   ; нулевой указатель результата?
        jz      .bad                       ; да - ошибка
        test    rsi, rsi                   ; пустой массив?
        jz      .bad                       ; да - ошибка
        mov     mx_ptr, rdi                ; mx_ptr = указатель на массив
        mov     mx_len, rsi                ; mx_len = длина массива
        mov     mx_out, rdx                ; mx_out = указатель результата
        mov     rax, [rdi]                 ; rax = arr[0]
        mov     mx_max, rax                ; mx_max = arr[0]
        mov     rax, mx_len                ; rax = длина
        mov     mx_i, rax                  ; mx_i = длина (пойдём с конца, как в примере)
        jmp     .condition                 ; переход к проверке условия
.while:  dec     mx_i                      ; dec rsi - уменьшаем счётчик
        mov     rcx, mx_i                  ; rcx = индекс (с конца)
        mov     rdx, mx_ptr                ; rdx = база массива
        mov     rax, [rdx + rcx * num_size]; rax = arr[i]
        cmp     mx_max, rax                ; сравниваем максимум с элементом
        jg      .condition                 ; если max > arr[i] - оставляем max (знаково!)
        mov     mx_max, rax                ; иначе сохраняем больший элемент
.condition:
        cmp     mx_i, 1                    ; элементов осталось больше 1?
        ja      .while                     ; да - продолжаем цикл
        mov     rcx, mx_out                ; rcx = указатель результата
        mov     rax, mx_max                ; rax = найденный максимум
        mov     [rcx], rax                 ; *out = max
        xor     rax, rax                   ; код 0 - успех
        jmp     .ret                       ; выход
.bad:   mov     rax, -1                    ; код -1 - ошибка
.ret:   leave                              ; разобрать кадр
        ret                                ; возврат

_start:
        push    rbp                         ; стековый кадр main
        mov     rbp, rsp                    ; новый кадр
        lea     rdi, [rel numbers]          ; указатель на массив
        mov     rsi, length                 ; длина массива
        lea     rdx, [rel out_val]          ; куда писать результат
        call    max                         ; rax: 0 / -1
        test    rax, rax                    ; успех?
        jnz     .err_empty                  ; нет - ошибка
        PRINT   msg_res                     ; текст перед результатом
        INT_TO_STR [rel out_val], num_buf   ; число -> строку; rax = длина
        test    rax, rax                    ; проверка результата
        js      .err_internal               ; rax < 0 - ошибка преобразования
        PRINT   num_buf                     ; вывести число
        PRINT   `\n`                        ; перевод строки
        EXIT    0                           ; код возврата 0
.err_empty:                                 ; ошибка max
        PRINT_ERR msg_empty                 ; сообщение красным
        EXIT    1                           ; код возврата 1
.err_internal:                              ; ошибка int_to_str
        PRINT_ERR "Ошибка: не удалось преобразовать число в строку"
        EXIT    2                           ; код возврата 2