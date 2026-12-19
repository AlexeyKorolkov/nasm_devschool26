%include "con_io.inc"               ; библиотека ввода-вывода

section .data
    msg_prompt db "Введите строку: ", 0
    msg_prompt_len equ $ - msg_prompt - 1
    
    msg_result db "Результат: ", 0
    msg_result_len equ $ - msg_result - 1
    
    newline db 10                   ; символ перевода строки

section .bss
    str_buffer resb 129             ; буфер для строки

section .text
global _start

_start:
    mov rdi, msg_prompt             ; приглашение ко вводу
    mov rsi, msg_prompt_len         ; длина приглашения
    call print                      ; выводим
    
    mov rdi, str_buffer             ; буфер для чтения
    call read                       ; читаем строку
    cmp rax, 0                      ; проверяем результат
    jl .exit                        ; если ошибка, выходим
    
    mov rdi, str_buffer             ; передаём буфер в функцию
    call reverse_string             ; переворачиваем строку
    
    mov rbx, rax                    ; сохраняем длину строки в rbx
    
    mov rdi, msg_result             ; подпись результата
    mov rsi, msg_result_len         ; длина подписи
    call print                      ; выводим
    
    mov rdi, str_buffer             ; адрес развёрнутой строки
    mov rsi, rbx                    ; её длина 
    call print                      ; выводим на экран
    
    mov rdi, newline                ; перевод строки
    mov rsi, 1                      ; длина 1 байт
    call print                      ; выводим перевод строки
    
.exit:
    mov rax, 60                     ; sys_exit
    xor rdi, rdi                    ; код возврата 0
    syscall                         ; завершаем программу

; Переворот строки
; rdi - указатель на строку
; возвращает rax - длина строки
reverse_string:
    push rbp                        ; сохраняем базу стека
    mov rbp, rsp                    ; устанавливаем новую базу
    sub rsp, 16                     ; 2 локальные переменные
    push rbx                        ; сохраняем rbx 
    
    mov [rbp - 8], rdi              ; сохраняем указатель на строку
    
    ; Ищем длину строки (до '\n' или '\0')
    mov rcx, 0                      ; счётчик символов
.find_len:
    mov al, [rdi + rcx]             ; читаем символ по индексу
    cmp al, 10                      ; это '\n'?
    je .found_len                   ; если да, то длина найдена
    cmp al, 0                       ; это '\0'?
    je .found_len                   ; если да, то длина найдена
    inc rcx                         ; переходим к следующему символу
    cmp rcx, 128                    ; достигли лимита буфера?
    jl .find_len                    ; если нет, продолжаем искать
    
.found_len:
    ; Заменяем '\n' на '\0', чтобы не разворачивать его
    mov byte [rdi + rcx], 0         ; терминатор вместо '\n'
    mov [rbp - 16], rcx             ; сохраняем длину
    mov rdx, rcx                    ; rdx = длина
    
    ; Разворачиваем строку
    mov rsi, 0                      ; индекс начала
    mov rdi, rdx                    ; индекс конца
    dec rdi                         ; на последний символ
    
.reverse_loop:
    cmp rsi, rdi                    ; индексы пересеклись?
    jge .end_reverse                ; если да, то разворот завершён
    
    mov r8, [rbp - 8]               ; адрес буфера
    mov al, [r8 + rsi]              ; символ с начала
    mov r9b, [r8 + rdi]             ; символ с конца
    mov [r8 + rsi], r9b             ; меняем местами
    mov [r8 + rdi], al              ; меняем местами
    
    inc rsi                         ; сдвигаем начало вправо
    dec rdi                         ; сдвигаем конец влево
    jmp .reverse_loop               ; повторяем
    
.end_reverse:
    mov rax, [rbp - 16]             ; возвращаем длину
    
    pop rbx                         ; восстанавливаем rbx
    mov rsp, rbp                    ; освобождаем фрейм
    pop rbp                         ; восстанавливаем базу
    ret                             ; возврат