%include "con_io.inc"

global _start

section .data

    prompt_first  db "Введите первое число: ", 0   ; первое приглашение
    prompt_second db "Введите второе число: ", 0   ; второе приглашение
    msg_result    db "Результат: ", 0              ; заголовок вывода

section .bss

    result_str resb 21          ; буфер под строку с суммой

section .text

_start:
    print prompt_first          ; печатаем "Введите первое число: "
    read                        ; читаем строку: rax - адрес, rdx - длина
    mov  rdi, rax               ; rdi = адрес строки
    call str_to_int             ; rax = первое число
    mov  rbx, rax               ; запоминаем его в rbx

    print prompt_second         ; печатаем "Введите второе число: "
    read                        ; читаем строку
    mov  rdi, rax               ; rdi = адрес строки
    call str_to_int             ; rax = второе число

    add  rax, rbx               ; складываем два числа

    mov  rdi, rax               ; rdi = сумма для int_to_str
    mov  rsi, result_str        ; rsi = буфер под строку
    call int_to_str             ; превращаем сумму в строку

    print msg_result            ; печатаем "Результат: "
    print result_str            ; печатаем сумму
    print newline               ; перевод строки

    mov  rax, 60                ; 60 - номер системного вызова exit
    xor  rdi, rdi               ; код возврата 0 - успешное завершение
    syscall
