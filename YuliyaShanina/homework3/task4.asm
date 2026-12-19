%include "con_io.inc"                   

global _start                           

section .data                          

    mi db "Введите строку: ", 0           
    mo db "Результат: ", 0            
    nl db 10, 0                         

section .bss                            

    buf resb 129                        ; max 128 символов + нуль-терминатор

section .text                          

_start:                                 
    mov rdi, mi                         
    call print
    mov rdi, buf                        ; читаем строку с клавиатуры
    mov rsi, 128                        ;   ограничение длины 
    call read

    mov rdi, buf                        ; передаем адрес строки в reverse
    call reverse                        ; переворачиваем строку через стек

    mov rdi, mo                         
    call print
    mov rdi, buf                        ; выводим перевернутую строку
    call print
    mov rdi, nl                         ; переводим строку
    call print

    mov rax, 60                         ; sys_exit
    xor rdi, rdi                        ; код возврата 0
    syscall

reverse:                                
    push rbp                            ; организуем стековый фрейм
    mov rbp, rsp
    xor rcx, rcx                        ; счетчик символов (длина строки) 0

.push_lp:                               ; кладем символы в стек по одному
    movzx rax, byte [rdi + rcx]         ; читаем очередной байт строки
    test al, al                         ; встретили нуль-терминатор?
    jz .pop_start                       ;   если да, переходим к снятию
    push rax                            ; кладём символ в стек 
    inc rcx                             ; увеличиваем счетчик длины
    jmp .push_lp                        ; повторяем цикл

.pop_start:                             ; подготовка к обратному проходу
    test rcx, rcx                       ; строка пустая?
    jz .done                            ;   если да, ничего не делаем
    xor rdx, rdx                        ; индекс записи в начало буфера 0

.pop_lp:                                ; снимаем символы в обратном порядке
    pop rax                             ; извлекаем верхний символ со стека
    mov [rdi + rdx], al                 ; записываем на текущую позицию
    inc rdx                             ; следующий индекс записи
    loop .pop_lp                        ; повторяем rcx раз

.done:                                  ; завершение подпрограммы
    mov rsp, rbp                        ; снимаем стековый фрейм
    pop rbp                             ; восстанавливаем старый rbp
    ret
