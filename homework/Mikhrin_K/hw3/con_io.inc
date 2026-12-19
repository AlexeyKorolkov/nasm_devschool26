section .data

err_header   db 27, "[1;31mОшибка: ", 0
err_tail     db 27, "[0m", 10, 0
newline      db 10, 0

msg_read_fail  db "не удалось прочитать данные из консоли", 0
msg_too_long   db "строка слишком длинная - максимум 128 символов", 0
msg_bad_number db "невозможно преобразовать строку в число - некорректные символы", 0
msg_overflow   db "число слишком большое и не помещается в знаковый qword", 0
msg_write_fail db "не удалось вывести данные", 0

section .bss

input_buf resb 129

section .text

print:
    push rbp
    mov  rbp, rsp
    xor  rdx, rdx

.count_len:
    cmp  byte [rsi + rdx], 0
    je   .do_write
    inc  rdx
    jmp  .count_len

.do_write:
    mov  rax, 1
    syscall
    cmp  rax, rdx
    jne  .write_error

    pop  rbp
    ret

.write_error:
    cmp  rdi, 2
    je   .give_up
    mov  rdi, msg_write_fail
    call error_exit

.give_up:
    mov  rax, 60
    mov  rdi, 1
    syscall

read:
    push rbp
    mov  rbp, rsp
    sub  rsp, 8

    %define input_len qword [rbp-8]

    mov  input_len, 0
    mov  rsi, input_buf
    mov  rdi, 0
    mov  rdx, 1

.char_loop:
    mov  rax, 0
    syscall
    cmp  rax, 0
    jl   .read_error
    je   .set_end

    cmp  byte [rsi], 10
    je   .set_end

    inc  rsi
    inc  input_len
    cmp  input_len, 129
    je   .too_long
    jmp  .char_loop

.set_end:
    mov  byte [rsi], 0
    mov  rdx, input_len
    mov  rax, input_buf
    leave
    ret

.read_error:
    mov  rdi, msg_read_fail
    call error_exit

.too_long:
    mov  rdi, msg_too_long
    call error_exit

str_to_int:
    push rbp
    mov  rbp, rsp
    mov  rsi, rdi
    xor  rax, rax
    xor  r8, r8
    mov  r9, 1

    cmp  byte [rsi], '-'
    jne  .parse_loop
    mov  r9, -1
    inc  rsi

.parse_loop:
    movzx rdx, byte [rsi]
    test  rdx, rdx
    je    .finish
    sub   rdx, '0'
    cmp   rdx, 0
    jl    .bad_char
    cmp   rdx, 9
    jg    .bad_char

    imul  rax, 10
    jo    .overflow
    imul  rdx, r9
    add   rax, rdx
    jo    .overflow
    inc   rsi
    inc   r8
    jmp   .parse_loop

.finish:
    test  r8, r8
    je    .bad_char
    pop   rbp
    ret

.bad_char:
    mov   rdi, msg_bad_number
    call  error_exit

.overflow:
    mov   rdi, msg_overflow
    call  error_exit

int_to_str:
    push rbp
    mov  rbp, rsp
    mov  r10, rsi
    xor  rcx, rcx
    cmp  rdi, 0
    jge  .digits
    mov  rcx, 1
    neg  rdi

.digits:
    mov  rax, rdi
    mov  r8, 10
    xor  r9, r9

.digit_loop:
    xor  rdx, rdx
    div  r8
    push rdx
    inc  r9
    test rax, rax
    jne  .digit_loop

    test rcx, rcx
    je   .copy_digits
    mov  byte [rsi], '-'
    inc  rsi

.copy_digits:
    test r9, r9
    jz   .finish
    pop  rdx
    add  rdx, '0'
    mov  [rsi], dl
    inc  rsi
    dec  r9
    jmp  .copy_digits

.finish:
    mov  byte [rsi], 0
    mov  rdx, rsi
    sub  rdx, r10
    pop  rbp
    ret

error_exit:
    push rbp
    mov  rbp, rsp
    push rdi

    mov  rsi, err_header
    mov  rdi, 2
    call print
    mov  rsi, [rbp-8]
    mov  rdi, 2
    call print
    mov  rsi, err_tail
    mov  rdi, 2
    call print

    mov  rax, 60
    mov  rdi, 1
    syscall

%macro print 1
    mov  rdi, 1
    mov  rsi, %1
    call print
%endmacro

%macro read 0
    call read
%endmacro