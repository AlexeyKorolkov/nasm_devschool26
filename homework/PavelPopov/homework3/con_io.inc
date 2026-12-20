%define stdin 0
%define stdout 1
%define stderr 2

%macro sys_write 3
mov rax, 1
mov rdi, %1 ; descriptor
mov rsi, %2 ; ptr to write
mov rdx, %3 ; len data
syscall
%endmacro

%macro sys_read 3
mov rax, 0
mov rdi, %1 ; descriptor
mov rsi, %2 ; data ptr
mov rdx, %3 ; bytes
syscall
%endmacro

section .rodata
    errorReadMes db 27, "[31mError: can't read in stdin", 27, "[0m", 10
    lenReadError equ $ - errorReadMes

    errorWriteMes db 27, "[31mError: can't write in stdout", 27, "[0m", 10
    lenWriteError equ $ - errorWriteMes

    errorBadEndMes db 27, "[31mError: incorrect end of data in buffer, maybe you write more than 127 sym", 27, "[0m", 10
    lenBadEndError equ $ - errorBadEndMes

    errorBadCharMes db 27, "[31mError: incorrect chars in str, expected digits", 27, "[0m", 10
    lenBadCharError equ $ - errorBadCharMes

    errorOverflowMes db 27, "[31mError: overflow 64bit num", 27, "[0m", 10
    lenOverflowError equ $ - errorOverflowMes

    errorNullPtrMes db 27, "[31mError: pointer was null", 27, "[0m", 10
    lenNullPtrError equ $ - errorNullPtrMes

section .text
print:
    cmp rdi, 0
    je err_null_ptr ; if nullptr => error
    xor rdx, rdx ; in rdx length of str, 0 by default

.len_loop:
    cmp byte [rdi + rdx], 0 ; if str[rdx] == '\0' - break
    je .write ;else ++rdx
    inc rdx
    jmp .len_loop

.write:
    cmp rdx, 0
    je .empty ;if in rdx 0 str is empty
    mov rsi, rdi
    sys_write stdout, rsi, rdx
    cmp rax, 0
    jl err_write
    clc
    ret

.empty:
    xor rax, rax
    clc
    ret



read:
    cmp rdi, 0
    je err_null_ptr
    
    mov rsi, rdi
    sys_read stdin, rsi, 128
    cmp rax, 0;
    jl err_read ; if rax < 0 was error
    je .empty_input ; == 0 => empty input

    cmp byte[rsi + rax - 1], 10 ; end of string must be == '\n'
    jne err_ow
    mov byte[rsi + rax - 1], 0 ; null term sym
    dec rax
    clc
    ret

.empty_input:
    mov byte[rsi], 0
    clc
    ret



str_to_int:
    cmp rdi, 0
    je err_null_ptr

    cmp byte [rdi], 0
    je err_bad_char

    xor r8, r8 ; r8 = sign flag
    mov al, byte [rdi]
    cmp al, '-'
    je .is_neg
    cmp al, '+'
    je .is_pos
    jmp .check_after_sign

.is_neg:
    mov r8, 1
.is_pos:
    inc rdi

.check_after_sign:
    cmp byte [rdi], 0 ; single sign char 
    je err_bad_char

    xor rax, rax ; num
    mov r9, 10

.parse_loop:
    movzx rcx, byte [rdi]
    cmp rcx, 0
    je .apply_sign

    cmp rcx, '0'
    jl err_bad_char
    cmp rcx, '9'
    jg err_bad_char

    sub rcx, '0'

    mul r9 ; rdx:rax = rax * 10
    test rdx, rdx ; rdx != 0 => overflow
    jnz err_overflow

    add rax, rcx
    jc err_overflow

    inc rdi
    jmp .parse_loop

.apply_sign:
    cmp r8, 1
    je .make_neg
    test rax, rax ; check overflow
    js err_overflow
    clc
    ret

.make_neg:
    mov rcx, 0x8000000000000000 ; abs(INT64_MIN)
    cmp rax, rcx
    ja err_overflow
    neg rax
    clc
    ret



int_to_str:
    cmp rsi, 0
    je err_null_ptr

    xor r8, r8 ; idx
    mov rax, rdi
    cmp rax, 0
    jge .convert

    mov byte [rsi], '-'
    inc r8
    neg rax

.convert:
    mov r9, 10
    xor rcx, rcx ; count digits

.div_loop:
    xor rdx, rdx
    div r9 ; rdx = abs(rax) % 10
    add rdx, '0'
    push rdx ; digs in stack
    inc rcx
    test rax, rax
    jnz .div_loop

.pop_loop:
    pop rax
    mov byte [rsi + r8], al
    inc r8
    dec rcx
    jnz .pop_loop

    mov byte [rsi + r8], 0 ; '\0'
    mov rax, r8 ; len str
    clc
    ret



err_bad_char:
    mov rsi, errorBadCharMes
    mov rdx, lenBadCharError
    jmp print_err

err_overflow:
    mov rsi, errorOverflowMes
    mov rdx, lenOverflowError
    jmp print_err

err_null_ptr:
    mov rsi, errorNullPtrMes
    mov rdx, lenNullPtrError
    jmp print_err

err_ow:
    mov rsi, errorBadEndMes
    mov rdx, lenBadEndError
    jmp print_err

err_write:
    mov rsi, errorWriteMes
    mov rdx, lenWriteError
    jmp print_err

err_read:
    mov rsi, errorReadMes
    mov rdx, lenReadError
    jmp print_err

print_err:
    mov rax, 1
    mov rdi, stderr
    syscall
    mov rax, -1
    stc
    ret
