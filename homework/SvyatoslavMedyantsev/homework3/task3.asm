%include "../con_io.inc"

global _start
section .data
    msg_first    db "Введите первое число: ", 0
    msg_second   db "Введите второе число: ", 0
    msg_result   db "Результат: ", 0
    err_overflow db "Ошибка: сумма выходит за пределы qword", 0

section .bss
    input  resb MAX_INPUT + 1
    buffer resb NUM_SIZE

section .text
_start:
    mov rdi, msg_first
    call print
    jc .fail
    mov rdi, input
    call read
    jc .fail
    mov rdi, input
    call str_to_int
    jc .fail
    mov rbx, rax        ; первое число

    mov rdi, msg_second
    call print
    jc .fail
    mov rdi, input
    call read
    jc .fail
    mov rdi, input
    call str_to_int
    jc .fail

    add rbx, rax
    jo .overflow
    mov rdi, rbx
    mov rsi, buffer
    call int_to_str
    mov rbx, rax
    mov rdi, msg_result
    call print
    jc .fail
    mov rdi, rbx
    call print
    jc .fail
    mov rdi, newline
    call print
    jc .fail
    mov rax, 60         ; exit
    xor rdi, rdi
    syscall
.fail:
    mov rax, 60
    mov rdi, 1          ; код ошибки
    syscall
.overflow:
    mov rdi, err_overflow
    call print_error
    jmp .fail
