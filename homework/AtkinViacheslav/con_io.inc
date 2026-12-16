section .data
    err_msg db 27, "[31mОшибка", 27, "[0m", 10
    err_len equ $ - err_msg

;section .bss ; оказалось не нужно тк мы не привязаны к именно этому буферу, иначе очень плохая библиотека
;    input_buffer resb 128 ; зарезервировать 128 байт для ввода

section .text
; @brief print - вывод строки в stdout
; @param RDI - указатель на строку
; @param RSI - длина строки
; @return RAX - 0 при успехе, -1 при ошибке
print:
    push rbp ; remember base last func
    mov rbp, rsp ; перемещаем базу на текущее положение стека
    mov rdx, rsi ; длина в rdx
    mov rsi, rdi ; указатель в rsi
    mov rax, 1 ; write
    mov rdi, 1 ; stdout
    syscall
    test rax, rax ; круто так как быстрее cmp
    js .w_error
    xor rax, rax ; успех = 0
    mov rsp, rbp ; перемещаем стек
    pop rbp ; забираем предыдущую базу
    ret
.w_error:
    mov rdi, err_msg
    mov rsi, err_len
    call print_error
    mov rax, -1 ; вернули код ошибки
    mov rsp, rbp
    pop rbp
    ret

; @brief print_error - вывод строки в stderr
; @param RDI - указатель на строку
; @param RSI - длина строки
; @return RAX - результат системного вызова write
print_error:
    push rbp
    mov rbp, rsp
    mov rdx, rsi ; длина в rdx
    mov rsi, rdi ; указатель на строку
    mov rdi, 2 ; stderr
    mov rax, 1 ; write
    syscall
    mov rsp, rbp
    pop rbp
    ret

; @brief read - чтение строки с клавиатуры (до 128 байт)
; @param RDI - указатель на буфер
; @return RAX - количество прочитанных байт или -1 при ошибке
read:
    push rbp
    mov rbp, rsp
    mov rsi, rdi ; берем буфер
    mov rax, 0 ; читаем 
    mov rdi, 0 ; stdin
    mov rdx, 128 ; размер
    syscall
    test rax, rax
    js .r_error
    test rax, rax
    jz .done_read ; если ничего не ввели, ничего не удаляем 
    mov byte[rsi + rax - 1], 0 ; удаляем \n
.done_read:
    mov rsp, rbp ; перемещаем стек
    pop rbp ; забирам предыдущую базу
    ret
.r_error:
    mov rdi, err_msg
    mov rsi, err_len
    call print_error
    mov rax, -1 ; вернули код ошибки
    mov rsp, rbp
    pop rbp
    ret

; @brief str_to_int - преобразование строки в число
; @param RDI - указатель на строку
; @return RAX - число или -1 при ошибке
str_to_int:
    push rbp
    mov rbp, rsp
    push rbx
    xor rax, rax
    xor rbx, rbx ; флаг минуса
    mov cl, [rdi] ; берем первый символ
    cmp cl, '-' ; сравнение с -
    jne .loop ; если не минус, идем в цикл
    mov rbx, 1 ; ставим флаг минуса
    inc rdi ; сдвигаем указатель
.loop:
    movzx rcx, byte [rdi] ; берем текущий символ расширяем до 64 байт
    test rcx, rcx ; проверка на конец строки
    jz .done ; если 0, идем в конец
    cmp rcx, '0' ; сравнение с '0'
    jb .error ; если меньше '0' - ошибка
    cmp rcx, '9' ; сравнение с '9'
    ja .error ; если больше '9' - ошибка
    imul rax, rax, 10 ; rax = rax * 10
    sub rcx, '0' ; получаем число
    add rax, rcx ; rax = rax + цифра
    inc rdi ; следующий символ
    jmp .loop
.done:
    test rbx, rbx ; проверка флага минуса
    jz .exit ; если флаг 0 выходим
    neg rax ; если 1 инвертируем знак
.exit:
    pop rbx
    mov rsp, rbp
    pop rbp
    ret
.error:
    mov rdi, err_msg
    mov rsi, err_len
    call print_error
    mov rax, -1 ; код ошибки
    pop rbx
    mov rsp, rbp
    pop rbp
    ret

; @brief int_to_str - преобразование числа в строку
; @param RDI - число
; @param RSI - указатель на буфер
; @return RAX - указатель на начало строки или 0 при ошибке
int_to_str:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    mov rax, rdi ;  наше число
    mov rbx, rsi ; куда писать
    test rax, rax
    jnz .check_sign ; проверяем все кроме 0
    mov byte [rsi], '0' ; явно указан размер, иначе упадем
    mov byte [rsi + 1], 0 ; ананлогично
    mov rax, rbx
    jmp .exit
.check_sign:
    test rax, rax
    jns .positive ; если число положительное, прыгаем
    mov byte [rsi], '-'  ; записываем минус в буфер
    inc rsi ; сдвигаем указатель буфера
    neg rax ; делаем число положительным для деления
.positive:
    mov r12, rsi ; r12 = начало записи цифр (без учета минуса)
.loop_div:
    xor rdx, rdx ; rdx = 0
    mov rcx, 10
    div rcx ; делим rax на 10. Результат в rax, остаток в rdx
    add dl, '0' ; превращаем остаток в символ
    mov [rsi], dl ; записываем в буфер
    inc rsi ; сдвигаем указатель буфера
    test rax, rax ; если частное не ноль — продолжаем делить
    jnz .loop_div
    mov byte [rsi], 0 ; ставим нулевой байт в конец строки
    dec rsi ; встаем на последнюю записанную цифру
.reverse:
    cmp r12, rsi ; пока начало меньше конца
    jge .done_reverse
    mov al, [r12] ; меняем местами символы
    mov cl, [rsi]
    mov [r12], cl
    mov [rsi], al
    inc r12
    dec rsi
    jmp .reverse
.done_reverse:
    mov rax, rbx ; возвращаем указатель на начало строки
.exit:
    pop r12
    pop rbx
    mov rsp, rbp
    pop rbp
    ret

; @brief str_len - вычисление длины строки, не по заданию, понадобиться в другой задаче
; @param RDI - указатель на строку
; @return RAX - длина строки (0 при NULL)
str_len:
    push rbp
    mov rbp, rsp
    test rdi, rdi ; проверка на NULL
    jz .zero
    xor rax, rax
.loop:
    cmp byte [rdi + rax], 0
    je .done
    inc rax
    jmp .loop
.done:
    mov rsp, rbp
    pop rbp
    ret
.zero:
    xor rax, rax
    mov rsp, rbp
    pop rbp
    ret