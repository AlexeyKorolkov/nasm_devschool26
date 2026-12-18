global _start

%include "../con_io.inc"

section .data
    number1_msg db "Enter first number: "
    number1_len equ $ - number1_msg

    number2_msg db "Enter second number: "
    number2_len equ $ - number2_msg

    result_msg db "Result: "
    result_len equ $ - result_msg

    newline db 10                        ; Символ перевода строки

    ; ANSI-последовательности для вывода ошибки красным цветом
    error_msg db 27, "[31m", "Error: invalid number, overflow or I/O failure", 27, "[0m", 10
    error_len equ $ - error_msg

section .bss
    buffer resb 20                       ; Буфер для преобразования суммы в строку

section .text
_start:
    sub rsp, 16                          ; Резервируем место в стеке

    mov rdi, number1_msg                 ; Адрес первого приглашения
    mov rsi, number1_len                 ; Длина приглашения
    call read_number                     ; Читаем первое число

    cmp rdx, 0                           ; Проверяем результат
    jne .error

    mov [rsp], rax                       ; Сохраняем первое число в стеке

    mov rdi, number2_msg                 ; Адрес второго приглашения
    mov rsi, number2_len                 ; Длина приглашения
    call read_number                     ; Читаем второе число

    cmp rdx, 0                           ; Проверяем результат
    jne .error

    add rax, [rsp]                       ; Складываем два числа
    jo .error                            ; Проверяем переполнение (OF = 1)
    mov [rsp], rax                       ; Сохраняем сумму в стеке

    mov rdi, result_msg                  ; Адрес сообщения
    mov rsi, result_len                  ; Длина сообщения
    call print                           ; Выводим сообщение

    cmp rax, 0                           ; Проверяем результат вывода
    jne .error

    mov rdi, [rsp]                       ; Получаем сохранённую сумму
    mov rsi, buffer                      ; Адрес буфера
    mov rdx, 20                          ; Размер буфера
    call int_to_str                      ; Преобразуем сумму в строку

    cmp rax, -1                          ; Проверяем результат преобразования
    je .error

    mov rdi, rax                         ; Адрес полученной строки
    mov rsi, rdx                         ; Длина строки
    call print                           ; Выводим сумму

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
    add rsp, 16                          ; Освобождаем память в стеке
    mov rax, 60                          ; Системный вызов exit
    syscall


; Чтение и преобразование введённого числа
read_number:
    enter 144, 0                         ; Создаём стековый фрейм с буфером для ввода

    call print                           ; Выводим переданное приглашение

    cmp rax, 0                           ; Проверяем результат вывода
    jne .error

    lea rdi, [rbp-129]                   ; Получаем адрес буфера в стеке
    call read                            ; Читаем строку

    cmp rax, 0                           ; Проверяем результат чтения
    jl .error

    mov rsi, rax                         ; Длина прочитанной строки
    lea rdi, [rbp-129]                   ; Адрес прочитанной строки
    call str_to_int                      ; Преобразуем строку в число
    jmp .done

.error:
    xor eax, eax                         ; Обнуляем результат
    mov rdx, 1                           ; Возвращаем признак ошибки

.done:
    leave                                ; Освобождаем локальную память
    ret                                  ; Возвращаем управление