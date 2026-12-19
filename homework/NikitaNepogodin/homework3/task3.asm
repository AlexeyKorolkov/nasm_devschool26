%include "con_io.inc"               ; библиотека ввода-вывода

section .data
    msg_prompt1 db "Введите первое число: ", 0
    msg_prompt1_len equ $ - msg_prompt1 - 1
    
    msg_prompt2 db "Введите второе число: ", 0
    msg_prompt2_len equ $ - msg_prompt2 - 1
    
    msg_result db "Результат: ", 0
    msg_result_len equ $ - msg_result - 1

section .bss
    input_buffer1 resb 129          ; буфер для первого ввода
    input_buffer2 resb 129          ; буфер для второго ввода
    str_buffer resb 129             ; буфер для вывода результата

section .text
global _start

_start:
    mov rdi, msg_prompt1            ; приглашение для первого числа
    mov rsi, msg_prompt1_len        ; длина приглашения
    call print                      ; выводим
    
    mov rdi, input_buffer1          ; буфер для чтения
    call read                       ; читаем строку с клавиатуры
    cmp rax, 0                      ; проверяем результат
    jl .exit_error                  ; если ошибка, выходим
    
    mov rdi, input_buffer1          ; передаём строку в парсер
    call str_to_int                 ; преобразуем в число
    cmp rdx, 1                      ; была ли ошибка?
    je .exit_error                  ; если да, то выходим с кодом 1
    
    mov rbx, rax                    ; сохраняем первое число в rbx
    
    mov rdi, msg_prompt2            ; приглашение для второго числа
    mov rsi, msg_prompt2_len        ; длина приглашения
    call print                      ; выводим
    
    mov rdi, input_buffer2          ; буфер для чтения
    call read                       ; читаем вторую строку
    cmp rax, 0                      ; проверяем результат
    jl .exit_error                  ; если ошибка, выходим
    
    mov rdi, input_buffer2          ; передаём строку в парсер
    call str_to_int                 ; преобразуем в число
    cmp rdx, 1                      ; была ли ошибка?
    je .exit_error                  ; если да, выходим
    
    add rax, rbx                    ; прибавляем первое число
    mov rbx, rax                    ; сохраняем сумму в rbx
    
    mov rdi, msg_result             ; подпись результата
    mov rsi, msg_result_len         ; длина подписи
    call print                      ; выводим
    
    mov rdi, rbx                    ; сумма чисел 
    mov rsi, str_buffer             ; буфер для строки
    call int_to_str                 ; преобразуем в строку
    
    mov rdi, rax                    ; адрес готовой строки
    mov rsi, rdx                    ; длина строки
    call print                      ; выводим результат
    
    mov rax, 60                     ; sys_exit
    xor rdi, rdi                    ; код возврата 0
    syscall                         ; завершаем программу
    
.exit_error:
    mov rax, 60                     ; sys_exit
    mov rdi, 1                      ; код возврата 1 (ошибка)
    syscall                         ; завершаем программу