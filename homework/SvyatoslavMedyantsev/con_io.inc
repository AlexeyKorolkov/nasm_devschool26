; con_io.inc - консольный ввод-вывод
; Аргументы в rdi, rsi. Результат в rax, при ошибке CF = 1.

MAX_INPUT equ 128
NUM_SIZE  equ 21                    ; знак, 19 цифр и ноль

section .data
    newline    db 10, 0
    io_red     db 27, "[31m", 0
    io_reset   db 27, "[0m", 10, 0
    err_read   db "Ошибка: не удалось прочитать строку", 0
    err_long   db "Ошибка: строка длиннее 128 байт", 0
    err_write  db "Ошибка: не удалось вывести строку", 0
    err_number db "Ошибка: некорректное число", 0
    err_range  db "Ошибка: число выходит за пределы qword", 0

section .text

; print(rdi - строка, оканчивающаяся нулём)
print:
    mov rsi, rdi
    mov rdi, 1                      ; stdout
    call write_str
    jnc .done
    mov rdi, err_write
    call print_error
.done:
    ret

; write_str(rdi - дескриптор, rsi - строка)
write_str:
    xor rdx, rdx
.length:
    cmp byte [rsi + rdx], 0
    je .write
    inc rdx
    jmp .length
.write:
    test rdx, rdx
    jz .done
    mov rax, 1                      ; write
    syscall
    cmp rax, -4                     ; прервано сигналом (EINTR) - повторяем
    je .write
    cmp rax, 0
    jle .error
    add rsi, rax                    ; записано не всё - дописываем остаток
    sub rdx, rax
    jmp .write
.done:
    clc
    ret
.error:
    stc
    ret

; print_error(rdi - сообщение)
print_error:
    push rdi
    mov rdi, 2                      ; stderr
    mov rsi, io_red
    call write_str
    pop rsi
    call write_str
    mov rsi, io_reset
    call write_str
    stc
    ret

; read(rdi - буфер на MAX_INPUT + 1 байт) -> rax = длина строки
read:
    mov rsi, rdi
    xor rdi, rdi                    ; stdin
    mov rdx, 1                      ; чтобы не захватить следующую строку
    xor r8, r8                      ; длина
.loop:
    mov rax, 0                      ; read
    syscall
    cmp rax, -4
    je .loop
    test rax, rax
    js .error
    jz .eof
    cmp byte [rsi], 10
    je .done
    cmp r8, MAX_INPUT
    jae .long
    inc rsi
    inc r8
    jmp .loop
.eof:
    test r8, r8
    jz .error
.done:
    mov byte [rsi], 0
    mov rax, r8
    clc
    ret
.long:
    mov rdi, err_long
    jmp print_error
.error:
    mov rdi, err_read
    jmp print_error

; str_to_int(rdi - строка) -> rax = число
str_to_int:
    xor rax, rax
    xor r8, r8                      ; 1 - число отрицательное
    cmp byte [rdi], '-'
    jne .plus
    inc r8
    inc rdi
    jmp .first
.plus:
    cmp byte [rdi], '+'
    jne .first
    inc rdi
.first:
    cmp byte [rdi], 0
    je .error
.loop:
    movzx rcx, byte [rdi]
    test rcx, rcx
    jz .sign
    sub rcx, '0'
    cmp rcx, 9
    ja .error
    imul rax, rax, 10
    jo .range
    sub rax, rcx                    ; копим со знаком минус, чтобы поместилось -2^63
    jo .range
    inc rdi
    jmp .loop
.sign:
    test r8, r8
    jnz .done
    neg rax
    jo .range
.done:
    clc
    ret
.error:
    mov rdi, err_number
    jmp print_error
.range:
    mov rdi, err_range
    jmp print_error

; int_to_str(rdi - число, rsi - буфер на NUM_SIZE байт) -> rax = адрес строки
int_to_str:
    mov rax, rdi
    add rsi, NUM_SIZE - 1           ; записываем цифры с конца буфера
    mov byte [rsi], 0
    test rax, rax
    jns .positive
    neg rax                         ; для -2^63 делим 2^63 без знака
.positive:
    mov rcx, 10
.loop:
    xor rdx, rdx
    div rcx
    add dl, '0'
    dec rsi
    mov [rsi], dl
    test rax, rax
    jnz .loop
    test rdi, rdi
    jns .done
    dec rsi
    mov byte [rsi], '-'
.done:
    mov rax, rsi
    clc
    ret
