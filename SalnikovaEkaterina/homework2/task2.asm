global _start

section .data
    fname   db "hello.txt", 0                ; имя файла
    msg     db "Hello world!", 10            ; строка для файла
    len     equ $ - msg                      ; её длина: 13 байтов
    err_msg db 27, "[1;31mОшибка: не удалось записать файл", 27, "[0m", 10
    err_len equ $ - err_msg                  ; 27 - ESC, [1;31m - красный, [0m - сброс

section .text
_start:
    mov rax, 2                     ; syscall open
    mov rdi, fname                 ; имя файла
    mov rsi, 0o1101                ; флаги: O_WRONLY(1) | O_CREAT(0o100) | O_TRUNC(0o1000)
    mov rdx, 0o644                 ; права доступа rw-r--r--
    syscall                        ; rax = номер файла или -код ошибки

    cmp rax, 0                     ; проверка открылся ли
    jl .fail                       ; rax < 0 - ошибка
    mov rbx, rax                   ; запоминаем номер файла

    mov rax, 1                     ; syscall write
    mov rdi, rbx                   ; номер файла копируем rbx в регистр rdi
    mov rsi, msg                   ; msg кладет в rsi адрес строки
    mov rdx, len                   ; сколько байтов
    syscall                        ; rax = сколько записалось

    cmp rax, len                   ; записано ли все?
    jl .fail                       ; меньше - ошибка

    mov rax, 3                     ; syscall close
    mov rdi, rbx
    syscall

    mov rax, 60                    ; exit(0) - успех
    xor rdi, rdi
    syscall

.fail:                             ; общий обработчик ошибок
    mov rax, 1                     ; write сообщения об ошибке
    mov rdi, 2                     ; в stderr (fd 2), чтобы не красить stdout
    mov rsi, err_msg
    mov rdx, err_len
    syscall
    mov rax, 60                    ; exit(1)
    mov rdi, 1
    syscall
