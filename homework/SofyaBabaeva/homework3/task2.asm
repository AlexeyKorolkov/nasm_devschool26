global _start

%include "../con_io.inc"

section .data
    numbers dq 1, 2, 3, 5, 0, 6, 3, 1    ; Массив знаковых чисел
    num_size equ 8                       ; Размер одного числа
    length equ ($-numbers)/num_size      ; Количество элементов массива
    newline db 10                        ; Символ перевода строки

    ; ANSI-последовательности для вывода ошибки красным цветом
    error_msg db 27, "[31m", "Error: cannot find or print maximum", 27, "[0m", 10
    error_len equ $ - error_msg

section .bss
    buffer resb 20                       ; 20 байтов для числа

section .text
_start:
    push qword length                    ; Передаём длину массива через стек
    push qword numbers                   ; Передаём адрес массива через стек
    call max                             ; Ищем максимальное значение
    add rsp, 16                          ; Удаляем параметры из стека

    cmp rdx, 0                           ; Проверяем результат поиска
    jne .error

    mov rdi, rax                         ; Найденное число
    mov rsi, buffer                      ; Адрес буфера
    mov rdx, 20                          ; Размер буфера для числа
    call int_to_str                      ; Преобразуем число в строку

    cmp rax, -1                          ; Проверяем результат преобразования
    je .error

    mov rdi, rax                         ; Адрес полученной строки
    mov rsi, rdx                         ; Длина строки
    call print                           ; Выводим результат

    cmp rax, 0                           ; Проверяем результат вывода
    jne .error

    mov rdi, newline                     ; Адрес символа перевода строки
    mov rsi, 1                           ; Длина — один байт
    call print                           ; Выводим перевод строки

    cmp rax, 0                           ; Проверяем результат вывода
    jne .error

    xor edi, edi                         ; Успешное завершение
    jmp .exit

.error:
    mov rdi, error_msg                   ; Адрес сообщения об ошибке
    mov rsi, error_len                   ; Длина сообщения
    call print_error                     ; Выводим ошибку
    mov rdi, 1                           ; Завершение с ошибкой

.exit:
    mov rax, 60                          ; Системный вызов exit
    syscall


max:
    .array equ 16                        ; Смещение параметра — адрес массива
    .count equ 24                        ; Смещение параметра — длина массива
    .index equ -8                        ; Смещение локальной переменной — индекс
    .maximum equ -16                     ; Смещение локальной переменной — максимум

    enter 16, 0                          ; Создаём стековый фрейм

    mov rdi, [rbp+.array]                ; Получаем адрес массива
    mov rsi, [rbp+.count]                ; Получаем длину массива

    cmp rsi, 0                           ; Проверяем количество элементов
    je .error                            ; Пустой массив — ошибка
    cmp rdi, 0                           ; Проверяем адрес массива
    je .error                            ; Нулевой адрес — ошибка

    mov [rbp+.index], rsi                ; Сохраняем начальное значение индекса
    mov rax, [rdi]                       ; Получаем первый элемент массива
    mov [rbp+.maximum], rax              ; Сохраняем начальный максимум

.while:
    dec qword [rbp+.index]               ; Уменьшаем индекс
    je .success                          ; Если индекс равен 0 — завершаем цикл

    mov rsi, [rbp+.index]                ; Получаем текущий индекс
    mov rax, [rdi+rsi*num_size]          ; Получаем очередной элемент массива

    cmp rax, [rbp+.maximum]              ; Сравниваем элемент с текущим максимумом
    jle .while                           ; Если меньше или равен — продолжаем цикл

    mov [rbp+.maximum], rax              ; Сохраняем новый максимум
    jmp .while                           ; Продолжаем цикл

.success:
    mov rax, [rbp+.maximum]              ; Возвращаем найденный максимум
    xor edx, edx                         ; Успешное выполнение
    jmp .done

.error:
    xor eax, eax                         ; Обнуляем результат
    mov rdx, 1                           ; Возвращаем признак ошибки

.done:
    leave                                ; Освобождаем локальную память
    ret                                  ; Возвращаем управление