%include "../con_io.inc"

global _start

section .data
    numbers dq 1, 2, 3, 5, 0, 6, 3, 1       ; исходный массив 64-битных чисел
    num_size equ 8                          ; размер одного элемента (qword = 8 байт)
    length equ ($ - numbers) / num_size     ; считаем количество элементов в массиве

    msg_result db "Наибольшее число: ", 0
    msg_err_len db "некорректная длина массива", 0
    newline db 10, 0

section .bss
    out_buf resb 32                         ; буфер под строку с результатом

section .text

_start:
    lea rdi, [numbers]                      ; первым аргументом передаем адрес массива
    mov rsi, length                         ; вторым аргументом передаем его длину
    call max                                ; ищем максимум (результат вернется в rax)

    mov r12, rax                            ; сохраняем максимум в r12, чтобы IO_PRINT не затер

    IO_PRINT msg_result                     ; выводим заголовок "Наибольшее число: "

    mov rdi, r12                            ; передаем найденный максимум для перевода в текст
    lea rsi, [out_buf]                      ; указываем буфер, куда записать строку
    call int_to_str                         ; переводим число в строку

    IO_PRINT out_buf                        ; выводим само число
    IO_PRINT newline                        ; переводим строку

    ; Завершение программы
    mov rax, 60                             ; номер системного вызова exit
    xor rdi, rdi                            ; код возврата 0 (успешное завершение)
    syscall

; Поиск наибольшего числа в массиве
; RDI - указатель на массив
; RSI - длина массива
; RAX - наибольшее значение

%define arr_ptr qword [rbp - 8]             ; указатель на начало массива
%define arr_len qword [rbp - 16]            ; оставшаяся длина / текущий индекс
%define max_val qword [rbp - 24]            ; текущий найденный максимум

max:
    push rbp
    mov rbp, rsp
    sub rsp, 24                             ; выделяем место в стеке под 3 локальные переменные

    mov arr_ptr, rdi                        ; сохраняем адрес массива в стек
    mov arr_len, rsi                        ; сохраняем длину массива в стек

    cmp arr_len, 0
    jle .empty                              ; отлавливаем пустой массив и отрицательную длину

    mov rdi, arr_ptr
    mov rax, [rdi]                          ; берем нулевой элемент как начальный максимум
    mov max_val, rax                        ; записываем его в переменную max_val

.while:
    dec arr_len                             ; уменьшаем индекс (идем с конца массива к началу)
    jz .done                                ; если дошли до 0 - все элементы проверены, выходим

    mov rdi, arr_ptr                        ; загружаем адрес массива из стека
    mov rsi, arr_len                        ; загружаем текущий индекс
    mov rax, [rdi + rsi * num_size]         ; достаем элемент по смещению (индекс * 8 байт)

    cmp rax, max_val                        ; сравниваем текущий элемент с максимумом
    jle .while                              ; если он меньше или равен - идем на следующий круг

    mov max_val, rax                        ; если больше - обновляем максимум
    jmp .while                              ; повторяем цикл

.done:
    mov rax, max_val                        ; кладем итоговый максимум в rax для возврата
    leave                                   ; освобождаем локальные переменные в стеке
    ret

.empty:
    mov rdi, msg_err_len                    ; передаем текст ошибки в fail_exit из con_io.inc
    jmp fail_exit                           ; выводим ошибку и завершаем программу
