%include "con_io.inc"

global _start

section .data
    numbers dq 1, 2, 3, 5, 0, 6, 3, 1
    num_size equ 8                         ; размер одного числа
    length equ ($ - numbers) / num_size    ; длина массива

    result_message db "Результат: "
    result_message_length equ $ - result_message

    newline db 10

    error_empty_message db 27, "[31m Ошибка массив пустой", 27, "[0m", 10
    error_empty_length equ $ - error_empty_message

section .bss
    number_buffer resb 32                  ; буфер для строки с результатом


MAX_PTR_LOCAL equ -8                       ; адрес массива
MAX_LEN_LOCAL equ -16                      ; длина массива

section .text
_start:
    mov rdi, numbers                       ; 1-й аргумент max: указатель на массив
    mov rsi, length                        ; 2-й аргумент max: длина массива
    call max                               ; в rax - наибольшее значение

    push rax                               ; сохраняем результат

    mov rdi, result_message                ; выводим "Результат: "
    mov rsi, result_message_length
    call print

    pop rax                                ; возвращаем результат

    mov rdi, rax                           ; число для преобразования
    mov rsi, number_buffer                 ; буфер для строки
    call int_to_str                        ; rax = длина строки

    mov rdi, number_buffer                 ; выводим число
    mov rsi, rax
    call print

    mov rdi, newline                       ; выводим перевод строки
    mov rsi, 1
    call print

    mov rax, SYS_EXIT                      ; завершаем программу с кодом 0
    xor rdi, rdi
    syscall

; @brief max - поиск максимального значения в массиве
; @param RDI - указатель на массив
; @param RSI - длина массива
; @return RAX - наибольшее значение
max:
    push rbp                               ; сохраняем старый rbp
    mov rbp, rsp                           ; создаём стековый фрейм
    sub rsp, 16                            ; место под 2 локальные переменные

    mov [rbp + MAX_PTR_LOCAL], rdi         ; сохраняем указатель в локальную переменную
    mov [rbp + MAX_LEN_LOCAL], rsi         ; сохраняем длину в локальную переменную

    test rsi, rsi                          ; массив пустой?
    jz .empty                              ; если да, то ошибка

    mov rax, [rdi]                         ; rax = первый элемент (пока максимум)
    mov rcx, 1                             ; индекс = 1 (первый элемент уже учтён)

.while:
    cmp rcx, [rbp + MAX_LEN_LOCAL]         ; индекс >= длины?
    jge .done                              ; если да, то выходим из цикла

    mov rdx, [rbp + MAX_PTR_LOCAL]         ; берём адрес массива из локальной
    mov rdx, [rdx + rcx * num_size]        ; текущий элемент numbers[rcx]
    cmp rdx, rax                           ; текущий > максимум?
    jle .next                              ; если нет, то пропускаем
    mov rax, rdx                           ; иначе обновляем максимум

.next:
    inc rcx                                ; следующий индекс
    jmp .while

.done:
    leave                                  ; восстанавливаем rsp и rbp
    ret                                    ; возвращаем максимум в rax

.empty:
    mov rdi, error_empty_message
    mov rsi, error_empty_length
    call error