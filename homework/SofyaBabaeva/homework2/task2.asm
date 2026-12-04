
global _start                                   ; делаем метку _start видимой извне

section .data                                   ; секция данных
    filename db "test.txt", 0                   ; имя файла, 0 - конец строки
    message db "Hello world!", 10               ; текст для записи в файл
    length equ $ - message                      ; длина текста в байтах

    ; ANSI-последовательности: 27, "[31m" - красный цвет, 27, "[0m" - сброс цвета
    open_error_msg db 27, "[31m", "Error: cannot open file", 27, "[0m", 10
    open_error_len equ $ - open_error_msg       ; длина сообщения об ошибке открытия

    write_error_msg db 27, "[31m", "Error: write failed", 27, "[0m", 10
    write_error_len equ $ - write_error_msg     ; длина сообщения об ошибке записи

    close_error_msg db 27, "[31m", "Error: cannot close file", 27, "[0m", 10
    close_error_len equ $ - close_error_msg     ; длина сообщения об ошибке закрытия

section .text                                   ; секция кода
_start:                                         ; точка входа в программу
    mov rax, 2                                  ; 2 - системный вызов open
    mov rdi, filename                           ; адрес имени файла
    mov rsi, 577                                ; открыть для записи (1), создать (64), очистить (512)
    mov rdx, 0o644                              ; права доступа к новому файлу
    syscall                                     ; открываем файл

    cmp rax, 0                                  ; проверяем результат открытия
    jl open_error                               ; если результат < 0 - ошибка
    mov r8, rax                                 ; сохраняем дескриптор файла

    mov rax, 1                                  ; 1 - системный вызов write
    mov rdi, r8                                 ; дескриптор открытого файла
    mov rsi, message                            ; адрес текста для записи
    mov rdx, length                             ; количество байтов
    syscall                                     ; записываем текст в файл

    cmp rax, length                             ; проверяем количество записанных байтов
    jne write_error                             ; если записаны не все - ошибка

    mov rax, 3                                  ; 3 - системный вызов close
    mov rdi, r8                                 ; дескриптор файла
    syscall                                     ; закрываем файл

    cmp rax, 0                                  ; проверяем результат закрытия
    jne close_error                             ; если результат не 0 - ошибка

    mov rax, 60                                 ; 60 - системный вызов exit
    mov rdi, 0                                  ; успешное завершение программы
    syscall                                     ; завершаем программу

open_error:                                     ; обработчик ошибки открытия
    mov rsi, open_error_msg                     ; адрес сообщения
    mov rdx, open_error_len                     ; длина сообщения
    jmp print_error                             ; переходим к общему выводу ошибки

write_error:                                    ; обработчик ошибки записи
    mov rsi, write_error_msg                    ; адрес сообщения
    mov rdx, write_error_len                    ; длина сообщения
    jmp print_error                             ; переходим к общему выводу ошибки

close_error:                                    ; обработчик ошибки закрытия
    mov rsi, close_error_msg                    ; адрес сообщения
    mov rdx, close_error_len                    ; длина сообщения

print_error:                                    ; общий вывод сообщения об ошибке
    mov rax, 1                                  ; 1 - системный вызов write
    mov rdi, 2                                  ; 2 - поток ошибок stderr
    syscall                                     ; выводим сообщение красным цветом

    mov rax, 60                                 ; 60 - системный вызов exit
    mov rdi, 1                                  ; завершение с ошибкой
    syscall                                     ; завершаем программу
