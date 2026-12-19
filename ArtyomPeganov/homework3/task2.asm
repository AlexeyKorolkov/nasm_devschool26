global _start

section .data
    numbers dq 1, 2, 3, 5, 0, 6, 3, 1, -9223372036854775808, 9223372036854775807
    num_size equ 8
    length equ ($ - numbers) / 8
    string_int db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    string_int_len equ $ - string_int
    max_error_message db 27, "[31m", "ERROR on max: empty arr", 27, "[0m", 10
    max_error_len equ $ - max_error_message
    print_endl db 10

section .text
_start:
    mov rdi, numbers                        ; в RDI указатель
    mov rsi, length                         ; в RSI длину массива
    call max                                ; ищем max
    test rdx, rdx                           ; смотрим на ошибки
    js .to_error

    mov rdi, rax                            ; знаковое число для its
    mov rsi, string_int                     ; строка для ответа
    mov rdx, string_int_len                 ; её длина
    call int_to_str                         ; записываем в строку
    test rax, rax                           ; смотрим ошибку
    js .to_error

    mov rdi, string_int                     ; число в строковом виде
    mov rsi, rax                            ; длина числа в стр виде
    call print                              ; принтим

    cmp rax, 0
    jle .to_error                           ; если ошибка

    mov rdi, print_endl                     ; вывод переноса
    mov rsi, 1
    call print

    mov rdi, 0                              ; готовим выход с нулём
    jmp .to_exit

.to_error:
    mov rdi, 1                              ; если была ошибка
.to_exit:
    mov rax, 60                             ; код exit (нужный rdi уже есть выше)
    syscall


; @brief  max - поиск максимального значения в массиве
; @param  RDI - указатель на массив
; @param  RSI - длина массива (беззнаковая)
; @return RAX - наибольшее значение
; @return RDX - код ошибки -1 если некорректная длина иначе 0
max:
    push rbp;
    mov rbp, rsp
    sub rsp, 32
    %define _max_arr qword [rbp - 8]        ; указатель на массив
    %define _max_len qword [rbp - 16]       ; длина массива
    %define _max_result qword [rbp - 24]    ; ответ
    %define _max_errc qword [rbp - 32]      ; код ошибки
    mov _max_arr, rdi
    mov _max_len, rsi
    mov _max_result, 0
    mov _max_errc, 0

    cmp _max_len, 0                         ; если пусто
    je .max_error
    mov rax, [rdi]                          ; пока в result идёт первый
    mov _max_result, rax
    lea rsi, [rdi + rsi * num_size]         ; rsi = указатель на end

    mov rax, _max_result                    ; RAX - max
.max_loop:
    cmp rax, [rdi]                          ; сравнение с максимумом
    jge .max_loop_condition                 ; скип если RAX не меньше
    mov rax, [rdi]                          ; иначе запишем
.max_loop_condition:
    add rdi, num_size                       ; на следующий в массиве
    cmp rdi, rsi
    jb .max_loop                            ; если it < end продолжаем
    mov _max_result, rax
    jmp .max_return                         ; в return

.max_error:
    mov rax, 1                              ; тут дальше выводим сообщение об ошибке
    mov rdi, 2                              ; stderr
    mov rsi, max_error_message
    mov rdx, max_error_len
    syscall
    mov _max_errc, -1

.max_return:
    mov rax, _max_result
    mov rdx, _max_errc
    %undef _max_arr
    %undef _max_len
    %undef _max_result
    %undef _max_errc
    leave
    ret

%include "con_io.inc"