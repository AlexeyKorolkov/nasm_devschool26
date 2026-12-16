%define MAX_INPUT 128        ; максимальная длина вводимой строки (по ТЗ)
%define SYS_READ  0          ; номер syscall read
%define SYS_WRITE 1          ; номер syscall write

%macro PRINT 2                 ; вывести строку в stdout
    lea rdi, [%1]              ; rdi = адрес строки (аргумент print)
    mov rsi, %2                ; rsi = длина строки (аргумент print)
    call print                 ; вызов подпрограммы print
%endmacro

%macro READ 1                  ; прочитать строку с клавиатуры
    lea rdi, [%1]              ; rdi = адрес буфера (аргумент read)
    call read                  ; вызов подпрограммы read
%endmacro

%macro STR_TO_INT 2            ; строка -> число
    lea rdi, [%1]              ; rdi = адрес строки (аргумент 1)
    lea rsi, [%2]              ; rsi = адрес приёмника (аргумент 2)
    call str_to_int            ; вызов подпрограммы str_to_int
%endmacro

%macro INT_TO_STR 2            ; число -> строка
    mov rdi, %1                ; rdi = число (аргумент 1)
    lea rsi, [%2]              ; rsi = адрес буфера (аргумент 2)
    call int_to_str            ; вызов подпрограммы int_to_str
%endmacro


section .data
    red: db 27, "[31m"       ; ANSI-код красного цвета (ESC + [31m)
    red_len equ $-red       ; длина последовательности красного
    reset: db 27, "[0m"      ; ANSI-код сброса цвета (ESC + [0m)
    reset_len equ $-reset    ; длина последовательности сброса

    e_read: db "read error", 10    ; сообщение: ошибка read
    e_read_len  equ $-e_read           ; его длина
    e_write: db "write error", 10   ; сообщение: ошибка write
    e_write_len equ $-e_write
    e_empty: db "empty string", 10  ; сообщение: пустая строка
    e_empty_len equ $-e_empty
    e_char: db "invalid char", 10  ; сообщение: нецифровой символ
    e_char_len  equ $-e_char
    e_ovf: db "overflow", 10      ; сообщение: переполнение
    e_ovf_len equ $-e_ovf


section .text

print_error_red:
    push rbp                   ; сохранить rbp вызывающего
    mov rbp, rsp               ; установить свой rbp
    push rdi                   ; сохранить адрес сообщения
    push rsi                   ; сохранить длину сообщения

    mov rax, SYS_WRITE         ; syscall write
    mov rdi, 2                 ; fd = stderr
    lea rsi, [rel red]         ; строка с ANSI-кодом красного
    mov rdx, red_len           ; длина ANSI-кода
    syscall                    ; вывести красный цвет

    pop rdx                    ; rdx = сохранённая длина сообщения
    pop rsi                    ; rsi = сохранённый адрес сообщения
    mov rax, SYS_WRITE         ; syscall write
    mov rdi, 2                 ; fd = stderr
    syscall                    ; вывести само сообщение

    mov rax, SYS_WRITE         ; syscall write
    mov rdi, 2                 ; fd = stderr
    lea rsi, [rel reset]       ; ANSI-код сброса цвета
    mov rdx, reset_len         ; длина ANSI-кода
    syscall                    ; вывести сброс цвета

    pop rbp                    ; восстановить rbp вызывающего
    ret                        ; возврат

print:
    push rbp                   ; стековый фрейм
    mov rbp, rsp               ; установить rbp
    mov rdx, rsi               ; 3-й аргумент write = длина
    mov rsi, rdi               ; 2-й аргумент write = адрес буфера
    mov rax, SYS_WRITE         ; syscall write
    mov rdi, 1                 ; fd = stdout
    syscall
    test rax, rax              ; проверка результата syscall
    jns .ok                    ; если >= 0 — успех, идём на выход
    lea rdi, [rel e_write]     ; иначе — адрес сообщения об ошибке
    mov rsi, e_write_len
    call print_error_red
.ok:
    pop rbp                    ; восстановить rbp
    ret                        ; возврат

read:
    push rbp                   ; стековый фрейм
    mov rbp, rsp               ; установить rbp
    mov rsi, rdi               ; rsi = буфер; rdi станет 0
    xor eax, eax               ; syscall read (номер 0), заодно rax = 0
    xor edi, edi               ; fd = stdin (0)
    mov edx, MAX_INPUT - 1     ; максимум байт
    syscall                    ; выполнить чтение; rsi сохраняется ядром
    test rax, rax              ; проверка результата syscall
    jle .err                   ; если <= 0 — ошибка/EOF
    mov rcx, rax               ; rcx = длина прочитанного
    dec rcx                    ; индекс последнего прочитанного символа
    cmp byte [rsi+rcx], 10     ; это символ '\n'?
    jne .nonl                  ; нет — длину не трогаем
    dec rax                    ; да — уменьшить длину на 1
.nonl:
    mov byte [rsi+rax], 0      ; завершить строку нулём по новой длине
    pop rbp                    ; восстановить rbp
    ret                        ; вернуть длину в rax
.err:
    lea rdi, [rel e_read]      ; адрес сообщения об ошибке
    mov rsi, e_read_len        ; длина сообщения
    call print_error_red       ; вывести красным в stderr
    mov rax, -1                ; вернуть -1 — сигнал ошибки
    pop rbp                    ; восстановить rbp
    ret                        ; возврат

str_to_int:
    push rbp                   ; стековый фрейм
    mov rbp, rsp               ; установить rbp
    xor rcx, rcx               ; rcx = индекс символа = 0
    xor eax, eax               ; rax = аккумулятор = 0
    mov r8, 1                  ; r8 = знак (+1 по умолчанию)
    cmp byte [rdi], 0          ; строка пустая?
    je .empty                  ; да — ошибка «пустая строка»
    cmp byte [rdi], '-'        ; первый символ '-'?
    jne .plus                  ; нет — проверить вариант с '+'
    mov r8, -1                 ; знак = -1
    inc rcx                    ; пропустить символ '-'
    jmp .loop                  ; перейти к циклу разбора
.plus:
    cmp byte [rdi], '+'        ; первый символ '+'?
    jne .loop                  ; нет — сразу к циклу разбора
    inc rcx                    ; пропустить символ '+'
.loop:
    movzx rdx, byte [rdi+rcx]  ; загрузить текущий символ (с расширением)
    test rdx, rdx              ; конец строки (нуль-терминатор)?
    jz .done                   ; да — завершить разбор
    sub rdx, '0'               ; превратить ASCII в цифру (0..9)
    cmp rdx, 9                 ; это цифра 0..9?
    ja .char                   ; нет — ошибка «некорректный символ»
    imul rax, rax, 10          ; rax *= 10
    jo .ovf                    ; переполнение при умножении — ошибка
    add rax, rdx               ; rax += цифра
    jo .ovf                    ; переполнение при сложении — ошибка
    inc rcx                    ; перейти к следующему символу
    jmp .loop                  ; продолжить цикл разбора
.done:
    cmp r8, -1                 ; знак отрицательный?
    jne .store                 ; нет — сохранить как есть
    neg rax                    ; да — сделать число отрицательным
    jo .ovf                    ; переполнение при отрицании — ошибка
.store:
    mov [rsi], rax             ; сохранить результат по адресу-приёмнику
    clc                        ; CF=0 — признак успеха
    pop rbp                    ; восстановить rbp
    ret                        ; возврат
.empty:
    lea rdi, [rel e_empty]     ; адрес сообщения «пустая строка»
    mov rsi, e_empty_len
    jmp .err_dispatch
.char:
    lea rdi, [rel e_char]      ; адрес сообщения «некорректный символ»
    mov rsi, e_char_len
    jmp .err_dispatch
.ovf:
    lea rdi, [rel e_ovf]       ; адрес сообщения «переполнение»
    mov rsi, e_ovf_len
.err_dispatch:                 ; единая точка вывода ошибки
    call print_error_red       ; вывести сообщение в stderr красным
    stc                        ; CF=1 — признак ошибки
    pop rbp                    ; восстановить rbp
    ret                        ; возврат

int_to_str:
    push rbp                   ; стековый фрейм
    mov rbp, rsp               ; установить rbp
    sub rsp, 48                ; локальный буфер под цифры: [rbp-48..rbp-8]
    cmp rdi, 0                 ; число == 0?
    jne .nz                    ; нет — обычный путь
    mov byte [rsi], '0'        ; да — записать символ '0'
    mov byte [rsi+1], 0        ; завершить строку нулём
    mov rax, 1                 ; длина = 1
    leave                      ; восстановить rsp/rbp
    ret                        ; возврат

.nz:
    xor r8, r8                 ; r8 = флаг знака (0 = положительное)
    cmp rdi, 0                 ; число отрицательное?
    jns .pos                   ; нет — оставить как есть
    neg rdi                    ; да — сделать положительным
    mov r8, 1                  ; запомнить, что знак был отрицательный
.pos:
    lea r9, [rbp-8]            ; r9 = указатель на конец локального буфера
    mov byte [r9], 0           ; нуль-терминатор в конце буфера
    mov rax, rdi               ; rax = число для преобразования
    mov r10, 10                ; делитель = 10
.div:
    xor rdx, rdx               ; обнулить rdx перед делением
    div r10                    ; rax = частное, rdx = остаток
    add dl, '0'                ; остаток - ASCII-цифра
    dec r9                     ; сдвинуть указатель назад (пишем с конца)
    mov [r9], dl               ; записать цифру в локальный буфер
    test rax, rax              ; ещё есть цифры?
    jnz .div                   ; да — повторить деление
    test r8, r8                ; число было отрицательным?
    jz .copy                   ; нет — пропустить добавление '-'
    dec r9                     ; да — сдвинуть указатель
    mov byte [r9], '-'         ; записать символ '-'
.copy:
    xor rax, rax               ; rax = счётчик длины = 0
.cl:
    mov dl, [r9]               ; загрузить символ из локального буфера
    test dl, dl                ; это нуль-терминатор?
    jz .cd                     ; да — копирование завершено
    mov [rsi], dl              ; записать символ в выходной буфер
    inc rsi                    ; следующий байт выходного буфера
    inc r9                     ; следующий байт локального буфера
    inc rax                    ; увеличить счётчик длины
    jmp .cl                    ; продолжить копирование
.cd:
    mov byte [rsi], 0          ; завершить выходную строку нулём
    leave                      ; восстановить rsp/rbp
    ret                        ; возврат (rax = длина строки)