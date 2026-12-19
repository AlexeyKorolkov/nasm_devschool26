%include "con_io.inc"                   

global _start                           

%define max_val [rbp - 8]                   ; имя локальной переменной максимума
                                            ;   внутри стекового фрейма max

section .data                           

    numbers  dq 1, 2, 3, 5, 0, 6, 3, 1      ; массив
    num_size equ 8                          ; размер одного числа
    length   equ ($ - numbers) / num_size   ; длина массива
    msg      db "Максимум: ", 0             
    nl       db 10, 0                       ; перевод строки

section .bss                            

    out_buf  resb 32                        ; буфер под строковое представление числа

section .text                           

_start:                                 
    mov rdi, numbers                        ; адрес массива
    mov rsi, length                         ; длина массива
    call max                                

    mov rdi, rax                            ; число для перевода в строку
    mov rsi, out_buf                        ; буфер для результата
    call int_to_str                         
    mov rdi, msg                            
    call print
    mov rdi, out_buf                        ; печатаем найденный максимум
    call print
    mov rdi, nl                             ; переводим строку
    call print

    mov rax, 60                             ; sys_exit
    xor rdi, rdi                            ; код возврата 0
    syscall

max:                                        ; НАЧАЛО ПОДПРОГРАММЫ
    push rbp                                ; организуем стековый фрейм
    mov rbp, rsp
    sub rsp, 8                              ; место под локальную переменную max_val
                                            ;   (выровнено по 8 байт)
    test rsi, rsi                           ; массив пустой?
    jz .done                                ;   если да, возвращаем 0
    mov rax, [rdi]                          ; берем первый элемент массива
    mov max_val, rax                        ; max_val = numbers[0]

.loop:                                      ; цикл обхода с конца массива
    dec rsi                                 ; уменьшаем индекс/счетчик
    jz .done                                ; дошли до начала — выходим
    mov rdx, [rdi + rsi * num_size]         ; читаем очередной элемент
    cmp rdx, max_val                        ; знаковое сравнение с максимумом
    jle .loop                               ;   если не больше, идем дальше
    mov max_val, rdx                        ; иначе обновляем max_val
    jmp .loop                           

.done:                                     
    mov rax, max_val                        ; возвращаем максимум в rax
    mov rsp, rbp                            ; снимаем стековый фрейм
    pop rbp                                 ; восстанавливаем старый rbp
    ret
