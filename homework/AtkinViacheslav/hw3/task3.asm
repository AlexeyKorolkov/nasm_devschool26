%include "../con_io.inc"
default rel
global _start

section .data
    call_msg1 db "Введите 1 число: "
    call_msg1_len equ $ - call_msg1
    call_msg2 db "Введите 2 число: "
    call_msg2_len equ $ - call_msg2
    msg_result db "Результат: "
    msg_result_len equ $ - msg_result
    msg_err db 27, "[31mПереполнение 64 бит", 27, "[0m", 10
    msg_err_len equ $ - msg_err
    newline db 10

section .bss
    first_num_str resb 128 ; для read
    sec_num_str resb 128
    num1 resq 1

section .text
_start:
    mov rdi, call_msg1
    mov rsi, call_msg1_len
    call print ; печатаем 1 сооб
    mov rdi, first_num_str
    call read ; читаем 1 число
    test rax, rax ; проверка ошибки
    js .err_exit
    cmp byte [first_num_str], 0
    js .empty_err ; проверка на пустую строку
    mov rdi, first_num_str
    call str_to_int ; переводим строку в число
    mov [num1], rax
    mov rdi, call_msg2
    mov rsi, call_msg2_len ; ананлогично с 1 числом
    call print
    mov rdi, sec_num_str
    call read
    test rax, rax
    js .err_exit
    cmp byte [sec_num_str], 0
    jz .empty_err
    mov rdi, sec_num_str
    call str_to_int
    add rax, [num1] ; складываем
    jo .overflow ; проверка на переполнение
    mov rdi, rax
    mov rsi, first_num_str
    call int_to_str ; переводим в строку
    mov rdi, msg_result
    mov rsi, msg_result_len
    call print ; печатаем 'результат: '
    mov rdi, first_num_str
    call str_len
    mov rsi, rax
    mov rdi, first_num_str
    call print ; печатаем результат
    mov rdi, newline
    mov rsi, 1
    call print
    mov rax, 60
    xor rdi, rdi
    syscall
.overflow:
    mov rdi, msg_err
    mov rsi, msg_err_len
    call print_error ; вывод ощибки переполнения
    mov rax, 60
    mov rdi, 1
    syscall
.empty_err:
    mov rdi, err_msg
    mov rsi, err_len
    call print_error ; ошибка ввод пустого
    mov rax, 60
    mov rdi, 1
    syscall
.err_exit:
    mov rax, 60
    mov rdi, 1 ; вернем код ошибки
    syscall