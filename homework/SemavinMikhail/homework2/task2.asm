global _start

section .data
    filename db "homework/SemavinMikhail/homework2/output.txt", 0

    message db "Hello world", 10
    length equ $ - message

    ; 27, "[31m" - красный цвет, 27, "[0m" - сброс цвета
    err_open db 27, "[31mОшибка: не удалось открыть файл", 27, "[0m", 10
    err_open_len equ $ - err_open

    err_write db 27, "[31mОшибка: не удалось записать в файл", 27, "[0m", 10
    err_write_len equ $ - err_write

    err_close db 27, "[31mОшибка: не удалось закрыть файл", 27, "[0m", 10
    err_close_len equ $ - err_close


section .text

_start:
    mov rax, 2                  ; Номер системного вызова open
    mov rdi, filename           ; Имя файла
    mov rsi, 577                 ; O_WRONLY | O_CREAT | O_TRUNC
    mov rdx, 420                 ; Права доступа 0644
    syscall                      ; Открываем файл

    test rax, rax                ; Проверяем результат open
    js .open_error               ; Переход при ошибке открытия

    mov r12, rax                 ; Сохраняем файловый дескриптор

    mov rsi, message             ; Адрес записываемой строки
    mov rdx, length              ; Количество оставшихся байтов

.write_loop:
    mov rax, 1                   ; Номер системного вызова write
    mov rdi, r12                 ; Файловый дескриптор
    syscall                      ; Записываем строку

    test rax, rax                ; Проверяем результат write
    js .write_failed             ; Переход при отрицательном результате
    jz .write_error              ; Ошибка, если записано 0 байтов

    add rsi, rax                 ; Перемещаем указатель на записанные байты
    sub rdx, rax                 ; Уменьшаем количество оставшихся байтов
    jnz .write_loop              ; Повторяем запись, если остались данные

    mov rax, 3                   ; Номер системного вызова close
    mov rdi, r12                 ; Дескриптор файла
    syscall                      ; Закрываем файл

    test rax, rax                ; Проверяем результат close
    js .close_error              ; Переход при ошибке закрытия

    mov rax, 60                  ; Номер системного вызова exit
    xor rdi, rdi                 ; Код успешного завершения
    syscall                      ; Завершаем программу

.open_error:
    mov rdi, err_open            ; Адрес сообщения об ошибке открытия
    mov rsi, err_open_len        ; Длина сообщения
    call print_error             ; Выводим сообщение
    jmp .exit_failure            ; Завершаем программу с ошибкой

.write_failed:
    cmp rax, -4                  ; Проверяем ошибку EINTR
    je .write_loop               ; Повторяем запись при EINTR
    jmp .write_error             ; Переходим к обработке ошибки записи

.write_error:
    mov rdi, err_write           ; Адрес сообщения об ошибке записи
    mov rsi, err_write_len       ; Длина сообщения
    call print_error             ; Выводим сообщение

    mov rax, 3                   ; Номер системного вызова close
    mov rdi, r12                 ; Дескриптор файла
    syscall                      ; Закрываем файл

    jmp .exit_failure            ; Завершаем программу с ошибкой

.close_error:
    mov rdi, err_close           ; Адрес сообщения об ошибке закрытия
    mov rsi, err_close_len       ; Длина сообщения
    call print_error             ; Выводим сообщение
    jmp .exit_failure            ; Завершаем программу с ошибкой

.exit_failure:
    mov rax, 60                  ; Номер системного вызова exit
    mov rdi, 1                   ; Код завершения с ошибкой
    syscall                      ; Завершаем программу


print_error:
    push r12                     ; Сохраняем регистр R12
    push r13                     ; Сохраняем регистр R13

    mov r12, rdi                 ; Сохраняем адрес сообщения
    mov r13, rsi                 ; Сохраняем длину сообщения

.print_loop:
    test r13, r13                ; Проверяем оставшееся количество байтов
    jz .print_done               ; Если сообщение выведено — завершаем

    mov rax, 1                   ; Номер системного вызова write
    mov rdi, 2                   ; Файловый дескриптор stderr
    mov rsi, r12                 ; Адрес сообщения
    mov rdx, r13                 ; Количество оставшихся байтов
    syscall                      ; Выводим сообщение в консоль

    test rax, rax                ; Проверяем результат write
    js .print_failed             ; Переход при ошибке
    jz .print_done               ; Завершаем при нулевой записи

    add r12, rax                 ; Перемещаем указатель
    sub r13, rax                 ; Уменьшаем количество байтов
    jmp .print_loop              ; Продолжаем вывод

.print_failed:
    cmp rax, -4                  ; Проверяем ошибку EINTR
    je .print_loop               ; Повторяем вывод при EINTR

.print_done:
    pop r13                      ; Восстанавливаем R13
    pop r12                      ; Восстанавливаем R12
    ret                          ; Возвращаемся к вызывающей инструкции
