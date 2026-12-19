%include "con_io.inc"                   

global _start                           

section .data                           

    m1  db "Введите первое число: ", 0    
    m2  db "Введите второе число: ", 0    
    mr  db "Результат: ", 0             
    nl  db 10, 0                        ; перевод строки 

section .bss                           

    b1      resb 129                    ; 128 символов + нуль-терминатор
    b2      resb 129                    
    out_buf resb 32                     ; буфер под строковое значение суммы

section .text                          

_start:                                 
    mov rdi, m1                         
    call print
    mov rdi, b1                         ; читаем строку с клавиатуры
    mov rsi, 128                        ; 128 символов
    call read
    mov rdi, b1                         ; переводим 1-ю строку в число
    call str_to_int
    test rdx, rdx                       ; была ошибка при разборе?
    jnz .err                            ;   если да, уходим на аварийный выход
    push rax                            ; сохраняем 1-е число в стеке
                                        ;   (пока читаем второе)

    mov rdi, m2                        
    call print
    mov rdi, b2                         ; читаем 2-ю строку с клавиатуры
    mov rsi, 128
    call read
    mov rdi, b2                         ; переводим 2-ю строку в число
    call str_to_int
    test rdx, rdx                       ; ошибка парсинга 2-го числа?
    jnz .err                            ;   если да, выходим с кодом 1

    pop rbx                             ; снимаем 1-е число со стека
    add rax, rbx                        ; rax = число1 + число2

    mov rdi, rax                        ; переводим сумму в строку
    mov rsi, out_buf                    ;   в буфер out_buf
    call int_to_str
    mov rdi, mr                         
    call print
    mov rdi, out_buf                    ; печатаем сумму
    call print
    mov rdi, nl                         ; переводим строку
    call print

    mov rax, 60                         ; sys_exit
    xor rdi, rdi                        ; код возврата 0 (успех)
    syscall

.err:                                   ; выход при некорректном вводе
    mov rax, 60                         ; sys_exit
    mov rdi, 1                          ; код возврата 1 (ошибка)
    syscall
