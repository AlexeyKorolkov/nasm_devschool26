section .data
    filename    db  'output.txt', 0     ; имя файла

    msg         db  'Hello world', 0xA  ; строка для записи
    msg_len     equ $ - msg

    ; escape-последовательности для красного текста
    err_open    db  `\033[31mError: cannot open file\033[0m\n`, 0
    err_open_len equ $ - err_open

    err_write   db  `\033[31mError: cannot write to file\033[0m\n`, 0
    err_write_len equ $ - err_write

    err_close   db  `\033[31mError: cannot close file\033[0m\n`, 0
    err_close_len equ $ - err_close

section .bss
    fd		resq 1		; место для файлового дескриптора

section .text
    global _start

_start:
    mov	    rax, 2              ; sys_open
    lea     rdi, [filename]	; путь к файлу
    mov     rsi, 0x241          ; O_WRONLY | O_CREAT | O_TRUNC
                                ;   0x241 = 0x200(O_TRUNC) + 0x40(O_CREAT) + 1(O_WRONLY)
    mov     rdx, 0644o          ; режим доступа (rw-r--r--)
    syscall

    test    rax, rax            ; проверка на отрицательное значение
    js      .open_error         ; если rax < 0 - ошибка
    mov     [fd], rax           ; сохраняем дескриптор

    mov     rax, 1              ; sys_write
    mov     rdi, [fd]           ; дескриптор файла
    lea     rsi, [msg]          ; указатель на данные
    mov     rdx, msg_len        ; длина
    syscall

    cmp     rax, msg_len
    jne     .write_error        ; если ошибка записи

    mov     rax, 3              ; sys_close
    mov     rdi, [fd]
    syscall

    test    rax, rax
    js      .close_error        ; если ошибка закрытия

    mov     rax, 60             ; sys_exit
    xor     rdi, rdi		; return 0
    syscall

.open_error:
    mov     rax, 1              ; sys_write
    mov     rdi, 2		; stderr
    lea     rsi, [err_open]
    mov     rdx, err_open_len
    syscall

    mov     rax, 60		; sys_exit
    mov     rdi, 1		; return 1
    syscall

.write_error:
    mov     rax, 1
    mov     rdi, 2		; stderr
    lea     rsi, [err_write]
    mov     rdx, err_write_len
    syscall

    mov     rax, 60
    mov     rdi, 2              ; return 2
    syscall

.close_error:
    mov     rax, 1
    mov     rdi, 2		; stderr
    lea     rsi, [err_close]
    mov     rdx, err_close_len
    syscall

    mov     rax, 60
    mov     rdi, 3              ; return 3
    syscall
