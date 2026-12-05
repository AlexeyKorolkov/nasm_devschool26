section .data
    msg          db  "Hello world", 10           ; строка + перевод строки
    msg_len      equ $ - msg                     ; длина msg
    default_path db  "hello.txt", 0              ; C-строка
    default_path_len equ $ - default_path - 1    ; длина без завершающего нуля 
    open_flags   equ 0x241
    open_mode    equ 0644o                       ; права rw-r--r--
    color_red    db  27, "[31m"
    color_red_len    equ $ - color_red
    color_reset  db  27, "[0m"
    color_reset_len  equ $ - color_reset
    err_open     db  "Ошибка: не удалось открыть/создать файл", 10
    err_open_len     equ $ - err_open
    err_write    db  "Ошибка: не удалось записать данные в файл", 10
    err_write_len    equ $ - err_write
    err_close    db  "Ошибка: не удалось закрыть файл", 10
    err_close_len    equ $ - err_close
    ok_msg       db  "OK: строка записана в файл ", 34
    ok_msg_len       equ $ - ok_msg
    ok_tail      db  34, 10
    ok_tail_len      equ $ - ok_tail

%macro WERR 2
    mov rax, 1
    mov rdi, 2                                   ; fd = stderr
    lea rsi, [rel %1]
    mov rdx, %2
    syscall
%endmacro

%macro ERR 3
    WERR color_red,   color_red_len              ; включили красный
    WERR %1, %2                                  ; сам текст ошибки
    WERR color_reset, color_reset_len            ; вернули цвет обратно
    mov rax, 60
    mov rdi, %3                                  ; код выхода
    syscall
%endmacro

section .text
    global _start

_start:
    ; По умолчанию пишем в hello.txt.
    lea r12, [rel default_path]                  ; r12 = указатель на путь
    mov r13, default_path_len                    ; r13 = длина пути
    mov rax, [rsp]                               ; argc
    cmp rax, 2
    jl  .open                                    ; аргументов нет - оставляем default
    mov r12, [rsp + 16]                          ; argv[1] (rsp+8 - argv[0], rsp+16 - argv[1])
    xor r13, r13
.scan:
    cmp byte [r12 + r13], 0
    je  .open
    inc r13
    jmp .scan

.open:
    mov rax, 2
    mov rdi, r12
    mov rsi, open_flags
    mov rdx, open_mode
    syscall
    test rax, rax                                ; отрицательный rax = -errno
    js  .fail_open
    mov r14, rax                                 ; запомнили fd

    ; Пишем msg в открытый файл.
    mov rax, 1
    mov rdi, r14
    lea rsi, [rel msg]
    mov rdx, msg_len
    syscall
    cmp rax, msg_len                             ; записалось ровно столько, сколько хотели?
    jne .fail_write                              ; нет (или ошибка) выходим
    mov rax, 3
    mov rdi, r14
    syscall
    test rax, rax
    js  .fail_close
    mov rax, 1
    mov rdi, 1
    lea rsi, [rel ok_msg]
    mov rdx, ok_msg_len
    syscall

    mov rax, 1
    mov rdi, 1
    mov rsi, r12                                 ; сам путь
    mov rdx, r13                                 ; его длина
    syscall

    mov rax, 1
    mov rdi, 1
    lea rsi, [rel ok_tail]
    mov rdx, ok_tail_len
    syscall
    mov rax, 60
    xor rdi, rdi
    syscall
.fail_open:   ERR err_open,  err_open_len,  2
.fail_write:  ERR err_write, err_write_len, 3
.fail_close:  ERR err_close, err_close_len, 4