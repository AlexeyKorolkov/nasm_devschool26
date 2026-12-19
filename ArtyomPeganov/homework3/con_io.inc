section .data
    read_error_message db 27, "[31m", "ERROR on reading", 27, "[0m", 10
    read_error_len equ $ - read_error_message
    print_error_message db 27, "[31m", "ERROR on printing", 27, "[0m", 10
    print_error_len equ $ - print_error_message
    sti_error_message db 27, "[31m", "ERROR on str_to_int", 27, "[0m", 10
    sti_error_len equ $ - sti_error_message
    its_error_message db 27, "[31m", "ERROR on int_to_str: no space in string", 27, "[0m", 10
    its_error_len equ $ - its_error_message

section .text

; @brief  read - Чтение с клавиатуры (упрощённый аналог scanf()). Ограничение по количеству символов: 128
; @param  RDI - указатель на буфер
; @param  RSI - размер буфера, не больше 128
; @return RAX - размер записанного (или код ошибки)
read:
    push rbp                                ; сохранить предыдущий фрейм
    mov rbp, rsp                            ; записать новый
    sub rsp, 32                             ; выделение места под пришедшие параметры
    %define _read_buffer qword [rbp - 8]    ; define имя для локального хранения указателя
    %define _read_capacity qword [rbp - 16]
    %define _read_errc qword [rbp - 24]
    mov _read_buffer, rdi                   ; вписать указатель
    mov _read_capacity, rsi                 ; вписать размер

    cmp _read_capacity, 128                 ; проверим capacity <= 128
    jbe .read_ok_capacity                   ; проверяем для unsigned
    mov _read_capacity, 128                 ; пишем 128 
.read_ok_capacity:                          ; сюда если capacity норм

    mov rax, 0                              ; код системного вызова read
    mov rdi, 0                              ; stdin
    mov rsi, _read_buffer                   ; передаем указатель
    mov rdx, _read_capacity                 ; и размер буфера
    syscall                                 ; читаем

    test rax, rax
    js .read_error                          ; jump если ошибка
    jz .read_return                         ; jump если EOF

    mov rdi, _read_buffer                   ; кладем начало строки
    cmp byte [rdi + rax - 1], 10            ; смотрим на перенос строки
    jnz .read_add_0                         ; скип если нет
    dec rax                                 ; срезаем перенос

.read_add_0:

    mov byte [rdi + rax], 0                 ; добавляем конец строки
    jmp .read_return                        ; и в return

.read_error:
    mov _read_errc, rax                     ; сохраним ошибку
    mov rax, 1                              ; тут дальше выводим сообщение об ошибке
    mov rdi, 2                              ; stderr
    mov rsi, read_error_message
    mov rdx, read_error_len
    syscall
    mov rax, _read_errc                     ; ставим код ошибки в return

.read_return:
    %undef _read_buffer                     ; убираем ненужные define
    %undef _read_capacity
    %undef _read_errc
    leave                                   ; убираем фрейм
    ret                                     ; возвращаемся к call


; @brief  print - Вывод на консоль (упрощённый аналог printf()).
; @param  RDI - указатель на text
; @param  RSI - длина текста
; @return RAX - размер отправленного (или код ошибки)
print:
    push rbp                                ; сохранить предыдущий фрейм
    mov rbp, rsp                            ; записать новый
    sub rsp, 32                             ; выделение места под пришедшие параметры
    %define _print_message qword [rbp - 8]  ; define имя для локального хранения указателя на текущее начало записи
    %define _print_left qword [rbp - 16]
    %define _print_printed qword [rbp - 24]
    %define _print_errc qword [rbp - 32]
    mov _print_message, rdi                 ; вписать указатель
    mov _print_left, rsi                    ; вписать размер
    mov _print_printed, 0

.print_loop:
    mov rax, 1                              ; код write
    mov rdi, 1                              ; код stdout
    mov rsi, _print_message                 ; указатель на строку
    add rsi, _print_printed                 ; сдвигаем для продолжения звписи
    mov rdx, _print_left                    ; сколько осталось вывести
    syscall

    test rax, rax
    js .print_error                         ; jump если ошибка
    jz .print_printed_return                ; jump в return с выводом длины

    sub _print_left, rax                    ; уменьшим остаток
    add _print_printed, rax                 ; увеличим готовое

    cmp _print_left, 0
    jz .print_printed_return                ; когда закончим return
    jmp .print_loop                         ; на следующий круг

.print_error:
    mov _print_errc, rax                    ; сохранить ошибку
    mov rax, 1                              ; тут дальше выводим сообщение об ошибке
    mov rdi, 2                              ; stderr
    mov rsi, print_error_message
    mov rdx, print_error_len
    syscall
    mov rax, _print_errc                    ; ставим в return код ошибки
    jmp .print_return

.print_printed_return:
    mov rax, _print_printed                 ; ставим длину в return
.print_return:
    %undef _print_message                   ; тут стираем define
    %undef _print_left
    %undef _print_printed
    %undef _print_errc
    leave                                   ; сносим стек
    ret                                     ; выводим


; @brief  str_to_int - Преобразование строки в число
; @param  RDI - строка с числом
; @param  RSI - длина строки
; @return RAX - полученное число
; @return RDX - код -1/-2/-3 если была ошибка empty/char/overflow (0 если все норм)
str_to_int:
    push rbp
    mov rbp, rsp
    sub rsp, 48
    %define _sti_string qword [rbp - 8]     ; исходная строка
    %define _sti_len qword [rbp - 16]       ; ее длина
    %define _sti_answer qword [rbp - 24]    ; число ответ
    %define _sti_index qword [rbp - 32]     ; индекс в строке
    %define _sti_sign byte [rbp - 40]       ; флажок знака числа
    %define _sti_errc qword [rbp - 48]      ; код ошибки
    mov _sti_string, rdi
    mov _sti_len, rsi
    mov _sti_answer, 0
    mov _sti_index, 0
    mov _sti_sign, '+'
    mov _sti_errc, 0
    
    cmp _sti_len, 1                         ; проверяем строку на длину
    jl .sti_err_empty

    mov rdi, _sti_string                    ; выносим из define чтобы обратится по []
    mov al, byte [rdi]                      ; берём первый символ
    cmp al, '-'                             ; если не минус скипаем смену знака и переход на символ
    jne .sti_no_neg
    mov _sti_sign, '-'                      ; ставим флаг минус
    inc _sti_index                          ; двигаем index
    cmp _sti_len, 2                         ; ещё раз проверяем строку на длину
    jl .sti_err_empty
.sti_no_neg:

    mov rax, 0                              ; тут будем считать ответ
.sti_loop:
    mov rdi, _sti_string                    ; выносим из define
    add rdi, _sti_index                     ; + index
    movzx ecx, byte [rdi]                   ; берем символ но индексу
    cmp ecx, '0'                            ; проверяем что он в диапазоне
    jb .sti_err_char
    cmp ecx, '9'
    ja .sti_err_char
    sub ecx, '0'                            ; приводим к 0-9
    imul rax, rax, 10                       ; умножим на 10
    jo .sti_err_overflow                    ; проверим overflow
    cmp _sti_sign, '-'                      ; смотря какой знак у ответа
    je .sti_loop_neg
    add rax, rcx                            ; прибавляем
    jmp .sti_loop_math_end
.sti_loop_neg:
    sub rax, rcx                            ; вычитаем
.sti_loop_math_end:
    jo .sti_err_overflow                    ; снова проверяем overflow
    mov _sti_answer, rax                    ; сохраним ответ
    inc _sti_index                          ; ++index
    mov rdi, _sti_index
    cmp rdi, _sti_len                       ; смотрим меньше ли index
    jb .sti_loop                            ; продолжаем если да
    jmp .sti_return                         ; идем в return

.sti_err_empty:                             ; ошибки ставят свои коды
    mov _sti_errc, -1
    jmp .sti_error
.sti_err_char:
    mov _sti_errc, -2
    jmp .sti_error
.sti_err_overflow:
    mov _sti_errc, -3
    jmp .sti_error

.sti_error:
    mov rax, 1                              ; тут дальше выводим сообщение об ошибке
    mov rdi, 2                              ; stderr
    mov rsi, sti_error_message
    mov rdx, sti_error_len
    syscall

.sti_return:
    mov rax, _sti_answer
    mov rdx, _sti_errc
    %undef _sti_string
    %undef _sti_len
    %undef _sti_answer
    %undef _sti_index
    %undef _sti_sign
    %undef _sti_errc
    leave
    ret


; @brief  int_to_str - Преобразование числа в строку
; @param  RDI - знаковое число
; @param  RSI - указатель на строку для записи
; @param  RDX - доступная для записи длина строки (жеалтельно 21 или больше) (нултерм только если есть под него место)
; @return RAX - получившаяся длина в знаковом представлении (-1 если длины строки не хватило)
int_to_str:
    push rbp
    mov rbp, rsp
    sub rsp, 32
    %define _its_int qword [rbp - 8]        ; исходное
    %define _its_string qword [rbp - 16]    ; указвтель на строку
    %define _its_len qword [rbp - 24]       ; ее длина
    %define _its_index qword [rbp - 32]     ; индекс в строке результата
    mov _its_int, rdi
    mov _its_string, rsi
    mov _its_len, rdx
    mov _its_index, 0

    cmp _its_len, 0                         ; проверка на длину
    je .its_error

    cmp _its_int, 0                         ; если не 0 скипаем
    jl .its_less_zero                       ; и переходим к отрицательному
    jg .its_no_less_zero                    ; или положительному

    mov rdi, _its_string                    ; если 0 то берем начало
    mov byte [rdi], '0'                     ; пишем 0
    cmp _its_len, 1                         ; смотрим место для нултерм
    je .its_zero_no_end
    mov byte [rdi + 1], 0                   ; конец строки если влезает
.its_zero_no_end:
    mov _its_index, 1                       ; длина для return
    jmp .its_return                         ; return

.its_less_zero:
    cmp _its_len, 1                         ; ещё проверка на длину
    je .its_error
    mov rdi, _its_string
    mov byte [rdi], '-'
    inc _its_index
.its_no_less_zero:

    mov rax, _its_int                       ; наше число для деления
    mov rdi, _its_string
    add rdi, _its_index                     ; index для записи
.its_loop:
    cqo                                     ; готовим rdx под остаток
    mov rcx, 10                             ; делитель
    idiv rcx                                ; делим
    test rdx, rdx
    jns .its_loop_noneg
    neg rdx                                 ; меняем знак rdx на + если был минус
.its_loop_noneg:
    add dl, '0'                             ; превращаем rdx в символ числа
    mov byte [rdi], dl                      ; закидываем в строку
    inc rdi                                 ; сдвигаемся по строке
    test rax, rax
    jz .its_reverse_for_return              ; если 0 то конец цикла
    sub rdi, _its_string                    ; из указателя в индекс
    cmp rdi, _its_len
    jge .its_error                          ; если в строке нет места то error
    add rdi, _its_string                    ; индекс в указатель
    jmp .its_loop

.its_reverse_for_return:
    mov rax, rdi
    sub rax, _its_string                    ; из указателя в индекс
    mov _its_index, rax                     ; сохраним полученную длину
    cmp rax, _its_len
    jae .its_rev_no_end
    mov byte [rdi], 0
.its_rev_no_end:
    dec rdi                                 ; ставим на последний
    mov rsi, _its_string                    ; указатель на начало
    cmp _its_int, 0                         ; если число неотрицательное скипаем отступ от минуса
    jge .its_rev_loop
    inc rsi
.its_rev_loop:
    mov al, byte [rsi]                      ; делаем swap
    mov dl, byte [rdi]
    mov byte [rsi], dl
    mov byte [rdi], al
    inc rsi                                 ; двигаем указатели
    dec rdi
    cmp rsi, rdi
    jb .its_rev_loop                        ; если указатели не встретились продолжаем
    jmp .its_return

.its_error:
    mov rax, 1                              ; тут дальше выводим сообщение об ошибке
    mov rdi, 2                              ; stderr
    mov rsi, its_error_message
    mov rdx, its_error_len
    syscall
    mov _its_index, -1

.its_return:
    mov rax, _its_index
    %undef _its_int
    %undef _its_string
    %undef _its_len
    %undef _its_index
    leave
    ret