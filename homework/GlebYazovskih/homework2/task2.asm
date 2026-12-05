
global _start                                   ; делаем метку _start видимой извне

section .data                                   ; секция данных
    file_name db "task2.txt", 0                 ; имя файла 
    file_message db "Hello world!", 10          ; текст записи в файл
    length equ $ - file_message                 ; длина текста записи в байтах

    ; ANSI-последовательности
    open_error_msg db 27, "[31m", "Error: cannot open file", 27, "[0m", 10
    open_error_len equ $ - open_error_msg       ; длина сообщения ошибки открытия

    write_error_msg db 27, "[31m", "Error: write failed", 27, "[0m", 10
    write_error_len equ $ - write_error_msg     ; длина сообщения ошибки записи

    close_error_msg db 27, "[31m", "Error: cannot close file", 27, "[0m", 10
    close_error_len equ $ - close_error_msg     ; длина сообщения ошибки закрытия


section .text                                   ; объявление секции кода
_start:                                         ; точка входа в программу
    mov rax, 2                                  ; 2 - системный вызов open
    mov rdi, file_name                          ; адрес имени файла
    mov rsi, 577                                ; открыть для записи, создать, очистить (1+64+512)
    mov rdx, 0o644                              ; права доступа к новому файлу
    syscall                                     ; открываем файл

    cmp rax, 0                                  ; проверяем результат открытия
    jl open_error                               ; если результат меньше чем 0, то ошибка
    mov rbx, rax                                ; сохраняем дескриптор файла

    mov rax, 1                                  ; 1 - системный вызов write
    mov rdi, rbx                                ; дескриптор открытого файла
    mov rsi, file_message                       ; адрес текста записи
    mov rdx, length                             ; количество байтов
    syscall                                     ; записываем текст в файл

    cmp rax, length                             ; проверка количество записанных байтов
    jne write_error                             ; если записаны не все, то ошибка

    mov rax, 3                                  ; 3 - системный вызов close
    mov rdi, rbx                                ; дескриптор файла
    syscall                                     ; закрываем файл

    cmp rax, 0                                  ; проверка результата закрытия
    jne close_error                             ; если результат не 0, то ошибка

    mov rax, 60                                 ; 60 - номер системного вызова exit
    mov rdi, 0                                  ; завершение программы без ошибок
    syscall                                     ; выполняем системный вызов exit


open_error:                                     ; обработка ошибки открытия
    mov rsi, open_error_msg                     ; адрес сообщения ошибки
    mov rdx, open_error_len                     ; длина сообщения ошибки
    jmp print_error                             ; переход к общему выводу ошибки

write_error:                                    ; обработка ошибки записи
    mov rsi, write_error_msg                    ; адрес сообщения ошибки
    mov rdx, write_error_len                    ; длина сообщения ошибки
    jmp print_error                             ; переходим к общему выводу ошибки

close_error:                                    ; обработка ошибки закрытия
    mov rsi, close_error_msg                    ; адрес сообщения ошибки
    mov rdx, close_error_len                    ; длина сообщения ошибки


print_error:                                    ; вывод сообщения ошибок
    mov rax, 1                                  ; 1 - системный вызов write
    mov rdi, 2                                  ; 2 - поток ошибок stderr
    syscall                                     ; выводим сообщение красным цветом

    mov rax, 60                                 ; 60 - системный вызов exit
    mov rdi, 1                                  ; завершение с ошибкой
    syscall                                     ; завершаем программу