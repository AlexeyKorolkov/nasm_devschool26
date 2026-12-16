global _start

SYS_WRITE equ 1                         ; константа системного вызова write
SYS_OPEN equ 2                          ; константа системного вызова open
SYS_CLOSE equ 3                         ; константа системного вызова close
SYS_EXIT equ 60                         ; константа систенмого вызова exit

STDERR equ 2                            ; дексриптор потока ошибок

OPEN_WRITE_ONLY equ 1                   ; открыть только для записи
OPEN_CREATE equ 64                      ; создать файл, если его еще не существует
OPEN_TRUNCATE equ 512                   ; очистить содержимое файла, если он уже существует
OPEN_FILE_FLAGS equ OPEN_WRITE_ONLY | OPEN_CREATE | OPEN_TRUNCATE ; флаги открытия файла
FILE_MODE equ 644o                      ; права файла rw-r--r--

EXIT_SUCCESS equ 0                      ; константа кода завершения с успехом
EXIT_FAIL equ 1                         ; константа кода завершения с ошибкой

section .data
    filename db "result.txt", 0         ; имя файла, 0 нужен чтобы открыть файл
    text db "Hello World", 10           ; строка для записи в файл с переводом строки
    text_length equ $ - text            ; длина строки

    error_open_message db 27, "[31m Ошибка открытия фйла", 27, "[0m", 10 ; 27 - ASCII код ESC, текст ошибки красным цветом
    error_opem_message_len equ $ - error_open_message

    error_write_message db 27, "[31m Ошибка записи в файл", 27, "[0m", 10
    error_write_message_len equ $ - error_write_message

    error_close_message db 27, "[31m Ошибка закрытия файла", 27, "[0m", 10
    error_close_message_len equ $ - error_close_message

section .text
_start:
    mov rax, SYS_OPEN                   ; задаем в регитср rax номер вызова open
    mov rdi, filename                   ; 1 аргумент: указываем имя файла
    mov rsi, OPEN_FILE_FLAGS            ; 2 аргумент: флаги открытия файла
    mov rdx, FILE_MODE                  ; 3 аргумент: права доступа если файл еще не был создан
    syscall                             ; пробуем открыть файл

    cmp rax, 0                          ; если rax < 0, значит произошла ошибка
    jl open_file_error                  ; jl - переходит на другую метку, если rax < 0

    mov rbx, rax                        ; сохраняем файловый дескриптор

    mov rax, SYS_WRITE                  ; указываем номер системного вызова write
    mov rdi, rbx                        ; 1 аргумент: файловый дескриптор
    mov rsi, text                       ; 2 аргумент: адрес строки
    mov rdx, text_length                ; 3 аргумент: длина строки
    syscall

    cmp rax, 0
    jl write_file_error

    mov rax, SYS_CLOSE                  ; указываем номер системного вызова close
    mov rdi, rbx                        ; файловый дескриптор
    syscall                             

    cmp rax, 0
    jl close_file_error

    mov rax, SYS_EXIT
    mov rdi, EXIT_SUCCESS
    syscall

open_file_error:
    mov rax, SYS_WRITE
    mov rdi, STDERR
    mov rsi, error_open_message
    mov rdx, error_opem_message_len
    syscall

    jmp finish_with_error

write_file_error:
    mov rax, SYS_WRITE
    mov rdi, STDERR
    mov rsi, error_write_message
    mov rdx, error_write_message_len
    syscall

    jmp finish_with_error

close_file_error:
    mov rax, SYS_WRITE
    mov rdi, STDERR
    mov rsi, error_close_message
    mov rdx, error_close_message_len
    syscall

    jmp finish_with_error

finish_with_error:
    mov rax, SYS_EXIT
    mov rdi, EXIT_FAIL
    syscall
    