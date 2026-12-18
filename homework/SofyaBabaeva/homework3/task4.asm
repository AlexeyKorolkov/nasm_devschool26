global _start

%include "../con_io.inc"

section .data
    input_msg db "Enter a string: "
    input_len equ $ - input_msg

    result_msg db "Result: "
    result_len equ $ - result_msg

    newline db 10                        ; Символ перевода строки

    ; ANSI-последовательности для вывода ошибки красным цветом
    error_msg db 27, "[31m", "Error: invalid input or I/O failure", 27, "[0m", 10
    error_len equ $ - error_msg

section .bss
    buffer resb 129                      ; Буфер для вводимой строки

section .text
_start:
    sub rsp, 16                          ; Резервируем место для длины строки

    mov rdi, input_msg                   ; Адрес сообщения для ввода строки
    mov rsi, input_len                   ; Длина сообщения
    call print                           ; Выводим запрос на ввод строки

    cmp rax, 0                           ; Проверяем результат вывода
    jne .error

    mov rdi, buffer                      ; Адрес буфера
    call read                            ; Читаем строку

    cmp rax, 0                           ; Проверяем результат чтения
    jl .error

    mov [rsp], rax                       ; Сохраняем длину строки в стеке

    mov rdi, buffer                      ; Адрес строки
    mov rsi, rax                         ; Длина строки
    call reverse                         ; Переворачиваем строку

    cmp rax, 0                           ; Проверяем результат
    jne .error

    mov rdi, result_msg                  ; Адрес сообщения
    mov rsi, result_len                  ; Длина сообщения
    call print                           ; Выводим сообщение

    cmp rax, 0                           ; Проверяем результат вывода
    jne .error

    mov rdi, buffer                      ; Адрес перевёрнутой строки
    mov rsi, [rsp]                       ; Получаем сохранённую длину
    call print                           ; Выводим строку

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


; Разворот строки с использованием стека
reverse:
    enter 16, 0                         ; Создаём стековый фрейм

    mov [rbp-8], rdi                    ; Сохраняем адрес строки
    mov [rbp-16], rsi                   ; Сохраняем длину строки

    cmp rdi, 0                         ; Проверяем адрес строки
    je .error

    cmp rsi, 128                       ; Проверяем длину строки
    ja .error

    cmp rsi, 0                         ; Проверяем, не пустая ли строка
    je .success                        ; Пустую строку переворачивать не нужно

    mov rcx, rsi                       ; Количество символов

.push_loop:
    movzx rax, byte [rdi]              ; Получаем очередной символ
    push rax                           ; Сохраняем символ в стеке
    inc rdi                            ; Переходим к следующему символу
    loop .push_loop                    ; Повторяем для всех символов

    mov rdi, [rbp-8]                   ; Восстанавливаем адрес начала строки
    mov rcx, [rbp-16]                  ; Восстанавливаем количество символов

.pop_loop:
    pop rax                            ; Извлекаем очередной символ из стека
    mov [rdi], al                     ; Записываем символ в буфер
    inc rdi                            ; Переходим к следующему байту
    loop .pop_loop                     ; Повторяем для всех символов

.success:
    xor eax, eax                       ; Успешное выполнение
    jmp .done

.error:
    mov rax, -1                        ; Возвращаем признак ошибки

.done:
    leave                              ; Освобождаем локальную память
    ret                                ; Возвращаем управление