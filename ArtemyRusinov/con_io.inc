SYS_READ  equ 0
SYS_WRITE equ 1
SYS_EXIT  equ 60

STDIN  equ 0
STDOUT equ 1
STDERR equ 2

BUFFER_SIZE equ 128

section .data
    err_read db 27, "[31mОшибка чтения с клавиатуры", 10, 27, "[0m"
    err_read_len equ $ - err_read
    err_write db 27, "[31mОшибка вывода в консоль", 10, 27, "[0m"
    err_write_len equ $ - err_write
    err_convert db 27, "[31mОшибка: невозможно преобразовать строку в число - некорректные символы", 10, 27, "[0m"
    err_convert_len equ $ - err_convert
    err_toolong db 27, "[31mОшибка: строка слишком длинная", 10, 27, "[0m"
    err_toolong_len equ $ - err_toolong

section .text

error:
    mov rax, SYS_WRITE
    mov rdx, rsi
    mov rsi, rdi
    mov rdi, STDERR
    syscall

    mov rax, SYS_EXIT
    mov rdi, 1
    syscall

strlen:
    push rbp
    mov rbp, rsp
    xor rax, rax
.loop:
    cmp byte [rdi + rax], 0
    je .done
    inc rax
    jmp .loop
.done:
    leave
    ret

print:
    push rbp
    mov rbp, rsp
    push rdi
    call strlen
    mov rdx, rax
    pop rsi
    mov rax, SYS_WRITE
    mov rdi, STDOUT
    syscall
    cmp rax, 0
    jl .err
    leave
    ret
.err:
    mov rdi, err_write
    mov rsi, err_write_len
    call error

read:
    push rbp
    mov  rbp, rsp
    push rbx
    push r12
    sub  rsp, 16

    mov  rbx, rdi
    xor  r12, r12

.loop:
    cmp  r12, BUFFER_SIZE
    jge  .toolong

    mov  rax, SYS_READ
    mov  rdi, STDIN
    lea  rsi, [rbp - 32]
    mov  rdx, 1
    syscall

    cmp  rax, 0
    jl   .err
    je   .done

    mov  al, byte [rbp - 32]
    cmp  al, 10
    je   .done

    mov  byte [rbx + r12], al
    inc  r12
    jmp  .loop

.done:
    mov  byte [rbx + r12], 0
    mov  rax, r12
    add  rsp, 16
    pop  r12
    pop  rbx
    leave
    ret

.toolong:
    mov  rdi, err_toolong
    mov  rsi, err_toolong_len
    call error

.err:
    mov  rdi, err_read
    mov  rsi, err_read_len
    call error

str_to_int:
    push rbp
    mov rbp, rsp

    xor rax, rax
    xor rcx, rcx
    xor r8, r8

    mov r9b, [rdi]
    cmp r9b, '-'
    je .minus
    cmp r9b, '+'
    je .plus
    jmp .loop

.minus:
    mov r8, 1
    inc rcx
    jmp .loop
.plus:
    inc rcx

.loop:
    movzx r9, byte [rdi + rcx]
    cmp r9, 0
    je .finish
    cmp r9, '0'
    jl .err
    cmp r9, '9'
    jg .err

    sub r9, '0'
    imul rax, 10
    add rax, r9
    inc rcx
    jmp .loop

.finish:
    test r8, r8
    jz .done
    neg rax
.done:
    leave
    ret
.err:
    mov rdi, err_convert
    mov rsi, err_convert_len
    call error

int_to_str:
    push rbp
    mov rbp, rsp
    push rbx
    mov rbx, rsi

    mov rax, rdi
    test rax, rax
    jns .positive

    mov byte [rsi], '-'
    inc rsi
    neg rax

.positive:
    test rax, rax
    jnz .digits
    mov byte [rsi], '0'
    inc rsi
    jmp .finish

.digits:
    mov r10, 10
    xor r9, r9
.push:
    xor rdx, rdx
    div r10
    add dl, '0'
    push rdx
    inc r9
    test rax, rax
    jnz .push

.pop:
    pop rdx
    mov [rsi], dl
    inc rsi
    dec r9
    jnz .pop

.finish:
    mov byte [rsi], 0
    mov rax, rbx
    pop rbx
    leave
    ret
