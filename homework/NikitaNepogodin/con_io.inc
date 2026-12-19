section .data
    err_invalid_chars db "Ошибка: невозможно преобразовать строку в число - некорректные символы", 10, 0
    err_invalid_chars_len equ $ - err_invalid_chars - 1  ; длина без нулевого байта
    
    ansi_red db 27, "[31m"          ; escape-последовательность красного цвета
    ansi_red_len equ 5
    ansi_reset db 27, "[0m"         ; сброс атрибутов
    ansi_reset_len equ 4
    
    err_read db "Ошибка чтения", 10, 0
    err_read_len equ $ - err_read - 1  ; длина без нулевого байта
    
    err_write db "Ошибка записи", 10, 0
    err_write_len equ $ - err_write - 1  ; длина без нулевого байта

section .text

; Вывод ошибки в stderr красным цветом
; rdi - указатель на строку, rsi - длина
print_error:
    push rbp                        ; сохраняем базу стека
    mov rbp, rsp                    ; устанавливаем новую базу
    sub rsp, 16                     ; место под 2 локальные переменные
    mov [rbp - 8], rdi              ; сохраняем указатель на строку
    mov [rbp - 16], rsi             ; сохраняем длину
    
    mov rax, 1                      ; sys_write
    mov rdi, 2                      ; файловый дескриптор stderr
    mov rsi, ansi_red               ; адрес ANSI-кода
    mov rdx, ansi_red_len           ; длина кода
    syscall                         ; включаем красный цвет
    cmp rax, 0                      ; проверяем результат
    jl .error_exit                  ; если ошибка, выходим
    
    mov rax, 1                      ; sys_write
    mov rdi, 2                      ; stderr
    mov rsi, [rbp - 8]              ; адрес строки ошибки
    mov rdx, [rbp - 16]             ; длина строки
    syscall                         ; выводим текст
    cmp rax, 0                      ; проверяем результат
    jl .error_exit                  ; если ошибка, выходим
    
    mov rax, 1                      ; sys_write
    mov rdi, 2                      ; stderr
    mov rsi, ansi_reset             ; код сброса цвета
    mov rdx, ansi_reset_len         ; длина кода
    syscall                         ; возвращаем обычный цвет
    cmp rax, 0                      ; проверяем результат
    jl .error_exit                  ; если ошибка, выходим
    
.error_exit:
    mov rsp, rbp                    ; освобождаем локальные переменные
    pop rbp                         ; восстанавливаем базу
    ret                             ; возврат

; Чтение с клавиатуры, макс 128 байт
; rdi - буфер, возвращает rax - количество прочитанных байт
read:
    push rbp                        ; сохраняем базу стека
    mov rbp, rsp                    ; устанавливаем новую базу
    
    mov rsi, rdi                    ; rsi = буфер для ввода
    mov rdx, 128                    ; ограничение: 128 байт
    mov rdi, 0                      ; файловый дескриптор stdin
    mov rax, 0                      ; sys_read
    syscall                         ; читаем из stdin
    
    cmp rax, 0                      ; проверяем код возврата
    jl .read_error                  ; отрицательное значение означает ошибку
    je .read_eof                    ; 0 означает конец файла
    
    mov byte [rsi + rax], 0         ; завершаем строку
    
    mov rsp, rbp                    ; освобождаем фрейм
    pop rbp                         ; восстанавливаем базу
    ret                             ; в rax уже лежит количество байт
    
.read_eof:
    mov byte [rsi], 0               ; пустая строка
    mov rax, 0                      ; возвращаем 0
    mov rsp, rbp                    ; освобождаем фрейм
    pop rbp                         ; восстанавливаем базу
    ret                             ; возврат
    
.read_error:
    mov rdi, err_read               ; сообщение об ошибке
    mov rsi, err_read_len           ; его длина
    call print_error                ; выводим красным в stderr
    mov rax, -1                     ; код ошибки для вызывающего
    mov rsp, rbp                    ; освобождаем фрейм
    pop rbp                         ; восстанавливаем базу
    ret                             ; возврат

; Вывод строки на консоль
; rdi - указатель, rsi - длина
print:
    push rbp                        ; сохраняем базу стека
    mov rbp, rsp                    ; устанавливаем новую базу
    
    mov rdx, rsi                    ; длина строки из rsi
    mov rsi, rdi                    ; указатель на строку из rdi
    mov rdi, 1                      ; файловый дескриптор stdout
    mov rax, 1                      ; sys_write
    syscall                         ; выводим в stdout
    
    cmp rax, 0                      ; проверяем результат
    jl .print_error                 ; если ошибка, выводим в stderr
    
    mov rsp, rbp                    ; освобождаем фрейм
    pop rbp                         ; восстанавливаем базу
    ret                             ; возврат
    
.print_error:
    mov rdi, err_write              ; сообщение об ошибке записи
    mov rsi, err_write_len          ; его длина
    call print_error                ; выводим красным в stderr
    mov rsp, rbp                    ; освобождаем фрейм
    pop rbp                         ; восстанавливаем базу
    ret                             ; возврат

; Преобразование строки в знаковое число
; rdi - строка, возвращает rax - число, rdx - 0 (успех) или 1 (ошибка)
str_to_int:
    push rbp                        ; сохраняем базу стека
    mov rbp, rsp                    ; устанавливаем новую базу
    sub rsp, 32                     ; 4 локальные переменные
    push rbx                        ; сохраняем rbx (callee-saved)
    
    mov [rbp - 8], rdi              ; текущий указатель на символ
    mov qword [rbp - 16], 0         ; накапливаемое значение числа
    mov qword [rbp - 24], 1         ; множитель знака
    mov qword [rbp - 32], 0         ; флаг "была ли хоть одна цифра"
    
    mov al, [rdi]                   ; читаем первый символ
    cmp al, '-'                     ; это минус?
    jne .parse_loop                 ; нет, переходим сразу к цифрам
    mov qword [rbp - 24], -1        ; запоминаем отрицательный знак
    inc qword [rbp - 8]             ; сдвигаем указатель на следующий символ
    
.parse_loop:
    mov rdi, [rbp - 8]              ; загружаем текущий указатель
    mov al, [rdi]                   ; читаем очередной символ
    
    cmp al, 10                      ; символ '\n'?
    je .end_parse                   ; да означает конец ввода
    cmp al, 0                       ; символ '\0'?
    je .end_parse                   ; да означает конец строки
    
    cmp al, '0'                     ; меньше '0'?
    jl .error                       ; некорректный символ
    cmp al, '9'                     ; больше '9'?
    jg .error                       ; некорректный символ
    
    sub al, '0'                     ; переводим ASCII в число
    movzx rbx, al                   ; rbx = цифра
    
    ; acc = acc * 10 + digit
    mov rax, [rbp - 16]             ; загружаем текущее значение
    mov rcx, 10                     ; множитель
    mul rcx                         ; rax = acc * 10
    add rax, rbx                    ; rax = acc * 10 + digit
    mov [rbp - 16], rax             ; сохраняем новое значение
    
    mov qword [rbp - 32], 1         ; помечаем, что была цифра
    inc qword [rbp - 8]             ; переходим к следующему символу
    jmp .parse_loop                 ; повторяем
    
.end_parse:
    cmp qword [rbp - 32], 0         ; была ли хоть одна цифра?
    je .error                       ; нет означает ошибку
    
    mov rax, [rbp - 16]             ; итоговое число без знака
    imul rax, [rbp - 24]            ; применяем знак
    mov rdx, 0                      ; флаг успеха
    pop rbx                         ; восстанавливаем rbx
    mov rsp, rbp                    ; освобождаем фрейм
    pop rbp                         ; восстанавливаем базу
    ret                             ; возврат
    
.error:
    mov rdi, err_invalid_chars      ; текст ошибки
    mov rsi, err_invalid_chars_len  ; его длина
    call print_error                ; выводим красным
    mov rax, 0                      ; результат при ошибке
    mov rdx, 1                      ; флаг ошибки
    pop rbx                         ; восстанавливаем rbx
    mov rsp, rbp                    ; освобождаем фрейм
    pop rbp                         ; восстанавливаем базу
    ret                             ; возврат

; Преобразование числа в строку
; rdi - число, rsi - буфер, возвращает rax - указатель на начало строки, rdx - длина
int_to_str:
    push rbp                        ; сохраняем базу стека
    mov rbp, rsp                    ; устанавливаем новую базу
    sub rsp, 24                     ; 3 локальные переменные
    push rbx                        ; сохраняем rbx (callee-saved)
    
    mov [rbp - 8], rdi              ; исходное число
    mov [rbp - 16], rsi             ; адрес буфера
    mov rax, rdi                    ; рабочая копия числа
    mov qword [rbp - 24], 0         ; флаг "число отрицательное"
    
    cmp rdi, 0                      ; проверяем знак
    jge .convert_loop               ; если неотрицательное, то переходим к делению
    neg rax                         ; делаем положительным для деления
    mov qword [rbp - 24], 1         ; помечаем как отрицательное
    
.convert_loop:
    mov rbx, 10                     ; делитель
    xor rdx, rdx                    ; обязательно чистим rdx перед div
    div rbx                         ; rax = rax/10, rdx = остаток
    
    add dl, '0'                     ; цифра в ASCII
    mov [rsi], dl                   ; пишем в буфер
    inc rsi                         ; сдвигаем указатель
    
    cmp rax, 0                      ; частное стало нулём?
    jne .convert_loop               ; если нет, то продолжаем делить
    
    cmp qword [rbp - 24], 1         ; было ли число отрицательным?
    jne .reverse_str                ; если нет, то переходим сразу к развороту
    mov byte [rsi], '-'             ; дописываем минус в конец
    inc rsi                         ; сдвигаем указатель
    
.reverse_str:
    mov rcx, [rbp - 16]             ; rcx - начало буфера
    mov rdx, rsi                    ; rdx - за последним символом
    dec rdx                         ; rdx - на последний символ
    
.reverse_loop:
    cmp rcx, rdx                    ; указатели встретились?
    jge .done_reverse               ; если да, то разворот закончен
    
    mov al, [rcx]                   ; символ с начала
    mov bl, [rdx]                   ; символ с конца
    mov [rcx], bl                   ; меняем местами
    mov [rdx], al                   ; меняем местами
    
    inc rcx                         ; начало сдвигаем вправо
    dec rdx                         ; конец сдвигаем влево
    jmp .reverse_loop               ; повторяем
    
.done_reverse:
    mov byte [rsi], 10              ; дописываем '\n'
    inc rsi                         ; сдвигаем указатель
    mov byte [rsi], 0               ; терминатор C-строки
    
    mov rax, [rbp - 16]             ; возвращаем адрес начала буфера
    mov rdx, rsi                    ; возвращаем длину (включая '\n')
    sub rdx, rax                    ; rdx = конец - начало
    
    pop rbx                         ; восстанавливаем rbx
    mov rsp, rbp                    ; освобождаем фрейм
    pop rbp                         ; восстанавливаем базу
    ret                             ; возврат