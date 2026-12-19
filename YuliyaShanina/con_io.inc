%ifndef CON_IO_INC                      ; защита от повторного включения
%define CON_IO_INC                      ;   (как #ifndef в C)

section .data                           

    _red_on      db 27, "[31m", 0       ; включаем красный цвет
    _red_off     db 27, "[0m", 0        ; возвращаем обычный цвет
    _err_null    db "Передан пустой указатель буфера", 10, 0
    _err_read    db "Не удалось прочитать данные с клавиатуры", 10, 0
    _err_empty   db "Невозможно преобразовать строку в число: пустая строка", 10, 0
    _err_bad_chr db "Невозможно преобразовать строку в число: некорректные символы", 10, 0
    _err_conv    db "Ошибка: не удалось преобразовать число в строку", 10, 0

section .text                           

print_err:                              
    push rbp                            ; организуем стековый фрейм
    mov rbp, rsp
    test rdi, rdi                       ; указатель пустой?
    jz .done                            ;   если да, ничего не пишем
    push rdi                            ; сохраняем адрес сообщения

    mov rax, 1                          ; sys_write
    mov rdi, 2                          ; stderr
    mov rsi, _red_on                    ; включаем красный цвет
    mov rdx, 5                          ; длина "\e[31m"
    syscall

    pop rsi                             ; достаем текст ошибки
    xor rdx, rdx                        ; счетчик длины 0

.len:                                   ; считаем длину строки
    cmp byte [rsi + rdx], 0             ; дошли до нуля?
    je .msg                             ;   если да, печатаем
    inc rdx                             ; иначе следующий символ
    jmp .len

.msg:                                   ; сам текст ошибки
    mov rax, 1                          ; sys_write
    mov rdi, 2                          ; stderr (rsi, rdx готовы)
    syscall

    mov rax, 1                          ; sys_write
    mov rdi, 2                          ; stderr
    mov rsi, _red_off                   ; сбрасываем цвет
    mov rdx, 4                          ; длина "\e[0m"
    syscall

.done:
    mov rsp, rbp                        ; снимаем стековый фрейм
    pop rbp
    ret

read:                                   
    push rbp                            ; организуем стековый фрейм
    mov rbp, rsp
    test rdi, rdi                       ; буфер задан?
    jnz .check_len                      ;   если да, проверяем лимит
    mov rdi, _err_null                  ; иначе ошибка в stderr
    call print_err
    mov rax, -1                         ; признак ошибки
    jmp .out

.check_len:                             ; проверяем максимальную длину
    cmp rsi, 0                          ; лимит положительный?
    jg .call_read                       ;   если да, читаем
    mov rdi, _err_read                  ; иначе ошибка чтения
    call print_err
    mov rax, -1
    jmp .out

.call_read:                             
    mov rdx, rsi                        ; сколько байт максимум
    mov rsi, rdi                        ; куда писать
    xor rdi, rdi                        ; stdin
    xor rax, rax                        ; sys_read
    syscall
    cmp rax, 0                          ; ошибка ядра?
    jge .trim                           ;   нет, обрабатываем ввод
    mov rdi, _err_read                  ; да, пишем в stderr
    call print_err
    mov rax, -1
    jmp .out

.trim:                                  ; убираем '\n' в конце
    je .zero                            ; пустой ввод
    cmp byte [rsi + rax - 1], 10        ; последний байт '\n'?
    jne .zero                           ;   если нет, оставляем как есть
    dec rax                             ; иначе отбрасываем '\n'
    
.zero:                                  ; ставим нуль-терминатор
    mov byte [rsi + rax], 0             ; строка готова для print

.out:
    mov rsp, rbp                        ; снимаем стековый фрейм
    pop rbp
    ret

print:                                  
    push rbp                            ; организуем стековый фрейм
    mov rbp, rsp
    test rdi, rdi                       ; указатель валиден?
    jnz .len_init                       ;   да, считаем длину
    mov rdi, _err_null                  ; нет — ошибка в stderr
    call print_err
    mov rax, -1
    jmp .out

.len_init:
    xor rdx, rdx                        ; длина 0

.len:                                   ; ищем конец строки
    cmp byte [rdi + rdx], 0             ; встретили 0?
    je .wr                              ;   да, выводим
    inc rdx
    jmp .len

.wr:                                    ; пишем в stdout
    mov rsi, rdi                        ; адрес строки
    mov rdi, 1                          ; stdout
    mov rax, 1                          ; sys_write
    syscall
    cmp rax, 0                          ; запись прошла?
    jge .out                            ;   да, выходим
    mov rdi, _err_read                  ; нет — ошибка в stderr
    call print_err
    mov rax, -1

.out:
    mov rsp, rbp                        ; снимаем стековый фрейм
    pop rbp
    ret

str_to_int:                             
    push rbp                            ; организуем стековый фрейм
    mov rbp, rsp
    test rdi, rdi                       ; строка не NULL?
    jnz .init                           ;   да, начинаем разбор
    mov rdi, _err_null                  ; нет — ошибка в stderr
    call print_err
    xor rax, rax
    mov rdx, 1                          ; код ошибки 1
    jmp .out

.init:                                  
    xor rax, rax                        ; накопитель числа
    xor rdx, rdx                        ; флаг ошибки 
    xor r8, r8                          
    xor r9, r9                          ; были ли цифры?
    cmp byte [rdi], '-'                 ; начинается с '-'?
    jne .plus                           ;   нет, смотрим '+'
    mov r8, 1                           ; запоминаем минус
    inc rdi                             ; шагаем к цифрам
    jmp .loop

.plus:                                  
    cmp byte [rdi], '+'                 ; есть '+'?
    jne .loop                           ;   нет, сразу к цифрам
    inc rdi

.loop:                                  ; цикл по символам строки
    movzx rcx, byte [rdi]               ; очередной байт
    test cl, cl                         ; конец строки?
    jz .check_empty                     ;   да, проверяем цифры
    cmp cl, '0'                         ; меньше '0'?
    jb .bad_char                        ;   да, некорректный символ
    cmp cl, '9'                         ; больше '9'?
    ja .bad_char                        ;   да, некорректный символ
    mov r9, 1                           ; цифра найдена
    imul rax, 10                        ; сдвигаем разряд
    sub cl, '0'                         ; 
    add rax, rcx                        ; прибавляем к итогу
    inc rdi                             ; 
    jmp .loop

.check_empty:                           ; проверяем, не пусто ли
    test r9, r9                         ; была хоть одна цифра?
    jz .empty_err                       ;   нет, ошибка
    test r8, r8                         ; нужен минус?
    jz .ok                              ;   нет, число готово
    neg rax                             ; меняем знак

.ok:                                    ; успешный выход
    xor rdx, rdx                        ; rdx 0
    jmp .out

.empty_err:                             
    mov rdi, _err_empty
    call print_err
    xor rax, rax
    mov rdx, 1
    jmp .out

.bad_char:                              
    mov rdi, _err_bad_chr
    call print_err
    xor rax, rax
    mov rdx, 1

.out:
    mov rsp, rbp                        ; снимаем стековый фрейм
    pop rbp
    ret

int_to_str:                             
    push rbp                            ; организуем стековый фрейм
    mov rbp, rsp
    test rsi, rsi                       ; буфер задан?
    jnz .start                          ;   да, переводим
    mov rdi, _err_conv                  ; нет — ошибка в stderr
    call print_err
    mov rax, -1
    jmp .out

.start:                                 ; берём модуль числа
    mov rax, rdi                        ; исходное число
    xor r8, r8                          ; флаг минуса
    test rax, rax                       ; отрицательное?
    jge .pos                            ;   нет, идем делить
    mov r8, 1                           ; запоминаем '-'
    neg rax                             ; модуль числа

.pos:                                   ; деление на 10 в столбик
    xor rcx, rcx                        ; счетчик цифр
    mov rbx, 10                         ; основание системы

.div:                                   ; получаем цифры с конца
    xor rdx, rdx                        ; остаток 0
    div rbx                             ; rax /= 10, rdx = цифра
    add dl, '0'                         ; в ASCII
    push rdx                            ; кладём в стек
    inc rcx                             ; цифр стало на 1 больше
    test rax, rax                       ; ещё осталось?
    jnz .div                            ;   да, повторяем
    mov r9, rcx                         ; сохраняем длину
    test r8, r8                         ; нужен '-' в начале?
    jz .pop                             ;   нет, сразу цифры
    mov byte [rsi], '-'                 ; пишем '-'
    inc rsi
    inc r9                              ; учитываем '-' в длине

.pop:                                   ; вынимаем цифры в буфер
    pop rdx                             ; очередная цифра
    mov [rsi], dl                       ; записываем в строку
    inc rsi
    loop .pop                           ; повторяем rcx раз
    mov byte [rsi], 0                   ; нуль-терминатор
    mov rax, r9                         ; возвращаем длину

.out:
    mov rsp, rbp                        ; снимаем стековый фрейм
    pop rbp
    ret
%endif                                  
