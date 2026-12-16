global _start                           ; делаем метку _start видимой извне

section .data                                       ; секция данных
    filename db "task2.txt", 0                      ; название файла для записи
    message db "Hello world!", 10                   ; строка для вывода на консоль
    length equ $ - message                          ; количество байтов строки для вывода
    err_open db `\033[31msys_open error\033[0m\n`   ; строки для вывода ошибок
    len_open equ $ - err_open
    err_write db `\033[31msys_write error\033[0m\n`
    len_write equ $ - err_write
    err_close db `\033[31msys_close error\033[0m\n`
    len_close equ $ - err_close

section .text                           ; секция кода
_start:                                 ; точка входа в программу
    mov rax, 2                          ; 2 - номер системного вызова open
    mov rdi, filename                   ; аргумент для вызова open - имя файла для записи 
    mov rsi, 577                        ; флаги открытия, 577 = 1 (только запись) + 64 (создание) + 512 (очистка)
    mov rdx, 0644o                      ; права доступа, у создателя файла есть право на чтение 4 и запись 2 (4+2=6), у всех остальных только чтение
    syscall                             ; системный вызов open - дескриптор файла помещается в rax
    test rax, rax                       ; результат побитового И при ошибке будет равен -1
    js .error_open                      ; выставляется флаг SF и происходит переход на метку .error_open

    mov rdi, rax                        ; дескриптор из rax помещается в rdi
    mov rax, 1                          ; 1 - номер системного вызова write
    mov rsi, message                    ; адрес строки для вывода
    mov rdx, length                     ; количество байтов
    syscall                             ; выполнен системный вызов write
    cmp rax, length                     ; rax содержит количество записанных байтов и должен быть равен length
    jne .error_write

    mov rax, 3                          ; 3 - номер системного вызова close
    syscall                             ; выполнен системный вызов close
    test rax, rax
    js .error_close

    mov rax, 60                         ; 60 - номер системного вызова exit
    mov rdi, 0                          ; код возврата 0 - успешное завершение процесса
    syscall                             ; выполнен системный вызов exit

.error_open:                            ; метка для ошибки открытия
    mov rsi, err_open                   ; в случае каждой ошибки в rsi и rdx помещаются свои адрес строки и размер
    mov rdx, len_open
    jmp .print_error                    ; общая для ошибок часть кода вынесена в .print_error во избежание дублирования

.error_write:                           ; метка для ошибки записи
    mov rax, 3
    syscall                             ; закрытие файла перед выходом
    
    mov rsi, err_write
    mov rdx, len_write
    jmp .print_error

.error_close:                           ; метка для ошибки закрытия
    mov rsi, err_close
    mov rdx, len_close
    jmp .print_error

.print_error:                           ; метка вывода ошибки и выхода
    mov rax, 1
    mov rdi, 2                          ; 2 - дескриптор потока ошибок
    syscall                             ; вывод сообщения об ошибке

    mov rax, 60
    mov rdi, 1                          ; код возврата 1 - ошибка
    syscall                             ; системный вызов exit
