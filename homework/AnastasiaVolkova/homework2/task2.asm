global _start                              ; делаем метку _start видимой
SYS_WRITE  equ 1                           ; номер системного вызова write
SYS_OPEN   equ 2                           ; номер системного вызова open
SYS_CLOSE  equ 3                           ; номер системного вызова close
SYS_EXIT   equ 60                          ; номер системного вызова exit

STDERR     equ 2                           ; дескриптор потока ошибок

O_WRONLY   equ 1                           ; открыть только для записи
O_CREAT    equ 0x40                        ; создать файл, если его нет
O_TRUNC    equ 0x200                       ; если файл есть то очистить его

section .rodata                            ; секция констант
    filename    db "hello.txt", 0          ;

    text        db "Hello world", 10       ;
    text_len    equ $ - text               ;

    err_open    db 27, "[31mОшибка: не удалось открыть/создать файл", 27, "[0m", 10
    err_open_len  equ $ - err_open
    err_write   db 27, "[31mОшибка: не удалось записать в файл", 27, "[0m", 10
    err_write_len equ $ - err_write
    err_close   db 27, "[31mОшибка: не удалось закрыть файл", 27, "[0m", 10
    err_close_len equ $ - err_close

section .text                              ; секция кода
_start:                                    ;
    mov rax, SYS_OPEN                      ; номер вызова open
    mov rdi, filename                      ; 1-й аргумент: адрес имени файла
    mov rsi, O_WRONLY | O_CREAT | O_TRUNC  ; 2-й аргумент: флаги
    mov rdx, 0o644                         ; 3-й аргумент: права
    syscall                                ;
    test rax, rax                          ; проверяем знак результата
    js .open_error                         ; если отрицательный - ошибка открытия
    mov r12, rax                           ; сохраняем дескриптор файла в r12

    mov rax, SYS_WRITE                     ; номер вызова write
    mov rdi, r12                           ; 1-й аргумент: дескриптор файла
    mov rsi, text                          ; 2-й аргумент: адрес текста
    mov rdx, text_len                      ; 3-й аргумент: длина текста
    syscall                                ;
    cmp rax, text_len                      ; записалось ровно столько сколько нужно?
    jne .write_error                       ; нет - ошибка записи

    mov rax, SYS_CLOSE                     ; номер вызова close
    mov rdi, r12                           ; 1-й аргумент: дескриптор файла
    syscall                                ; в rax - 0 или код ошибки
    test rax, rax                          ; проверяем результат
    js .close_error                        ; отрицательный - ошибка закрытия

    mov rax, SYS_EXIT                      ; номер вызова exit
    xor rdi, rdi                           ; код возврата 0 - успешно
    syscall                                ; завершаем программу

.open_error:
    mov rsi, err_open                      ; адрес сообщения
    mov rdx, err_open_len                  ; длина сообщения
    jmp .print_error                       ; печатаем и выходим

.write_error:
    mov rax, SYS_CLOSE                     ; файл открыт - сначала закрываем его
    mov rdi, r12                           ; дескриптор файла
    syscall                                ;
    mov rsi, err_write                     ; адрес сообщения
    mov rdx, err_write_len                 ; длина сообщения
    jmp .print_error                       ; печатаем и выходим

.close_error:
    mov rsi, err_close                     ; адрес сообщения
    mov rdx, err_close_len                 ; длина сообщения

.print_error:
    mov rax, SYS_WRITE                     ; номер вызова write
    mov rdi, STDERR                        ; пишем в поток ошибок
    syscall                                ;
    mov rax, SYS_EXIT                      ; номер вызова exit
    mov rdi, 1                             ; код возврата 1 - ошибка
    syscall                                ; завершение программы