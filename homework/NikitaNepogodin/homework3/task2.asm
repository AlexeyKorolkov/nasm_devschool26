%include "con_io.inc"               ; библиотека ввода-вывода

%define max_ptr [rbp - 8]           ; имя для локальной переменной: указатель на массив
%define max_len [rbp - 16]          ; имя для локальной переменной: длина массива

section .data
    numbers dq 1, 2, 3, 5, 0, 6, 3, 1  ; исходный массив
    num_size equ 8                       ; размер элемента в байтах
    length equ ($ - numbers) / num_size  ; количество элементов
    
    msg_result db "Наибольшее число: ", 0
    msg_result_len equ $ - msg_result - 1

section .bss
    str_buffer resb 129             ; буфер под строку с числом

section .text
global _start

_start:
    mov rdi, numbers                ; адрес массива
    mov rsi, length                 ; количество элементов
    call max                        ; ищем максимум
    
    mov rbx, rax                    ; сохраняем максимум в rbx
    
    mov rdi, msg_result             ; текст-подпись
    mov rsi, msg_result_len         ; его длина
    call print                      ; выводим на экран
    
    mov rdi, rbx                    ; найденный максимум
    mov rsi, str_buffer             ; буфер для строки
    call int_to_str                 ; преобразуем в строку
    
    mov rdi, rax                    ; адрес готовой строки
    mov rsi, rdx                    ; длина строки
    call print                      ; выводим число
    
    mov rax, 60                     ; sys_exit
    xor rdi, rdi                    ; код возврата 0
    syscall                         ; завершаем программу

; Поиск максимального значения в массиве
; rdi - указатель на массив, rsi - длина
; возвращает rax - наибольшее значение
max:
    push rbp                        ; сохраняем базу стека
    mov rbp, rsp                    ; устанавливаем новую базу
    sub rsp, 16                     ; 2 локальные переменные
    push rbx                        ; сохраняем rbx
    
    mov max_ptr, rdi                ; адрес массива
    mov max_len, rsi                ; длина массива
    
    cmp rsi, 0                      ; проверяем пустой массив
    je .empty_array                 ; если пустой, возвращаем 0
    
    mov rax, [rdi]                  ; максимум = первый элемент
    mov rbx, 1                      ; начинаем со второго (индекс 1)
    
.loop:
    cmp rbx, max_len                ; индекс достиг длины?
    jge .end_loop                   ; если да, то выходим из цикла
    
    mov rcx, max_ptr                ; адрес массива
    lea rdx, [rcx + rbx * num_size] ; адрес элемента с индексом rbx
    mov r8, [rdx]                   ; читаем значение элемента
    
    cmp rax, r8                     ; текущий максимум больше?
    jge .next_iter                  ; если да, то ничего не меняем
    
    mov rax, r8                     ; иначе обновляем максимум
    
.next_iter:
    inc rbx                         ; переходим к следующему элементу
    jmp .loop                       ; повторяем проверку
    
.empty_array:
    mov rax, 0                      ; возвращаем 0 для пустого массива
    
.end_loop:
    pop rbx                         ; восстанавливаем rbx
    mov rsp, rbp                    ; освобождаем фрейм
    pop rbp                         ; восстанавливаем базу
    ret                             ; в rax идёт результат