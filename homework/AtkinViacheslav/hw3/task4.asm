%include "../con_io.inc"

global _start

section .data
    msg_prompt db "Введите строку: "
    msg_prompt_len equ $ - msg_prompt

    msg_result db "Результат: "
    msg_result_len equ $ - msg_result

    newline db 10

section .bss
    input_buffer resb 128

section .text
_start:
    mov rdi, msg_prompt
    mov rsi, msg_prompt_len
    call print
    mov rdi, input_buffer
    call read
    test rax, rax
    js .err_exit
    mov rdi, input_buffer
    call reverse
    mov rdi, msg_result
    mov rsi, msg_result_len
    call print
    mov rdi, input_buffer
    call str_len
    mov rsi, rax
    mov rdi, input_buffer
    call print
    mov rdi, newline
    mov rsi, 1
    call print
    mov rax, 60
    xor rdi, rdi
    syscall
.err_exit:
    mov rax, 60
    mov rdi, 1
    syscall

; данный способ есть в книге столярова (разворот при помощи стека)
; @brief reverse - разворот строки
; @param RDI - указатель на нуль-терминированную строку
; @return прямо в rdi меняется
reverse:
    push rbp
    mov rbp, rsp
    push rbx
    xor rcx, rcx
.loop_push:
    movzx rbx, byte [rdi + rcx]
    test rbx, rbx
    jz .end_push
    push rbx
    inc rcx
    jmp .loop_push
.end_push:
    test rcx, rcx
    jz .done
    mov rsi, rdi
.loop_pop:
    pop rbx
    mov byte [rsi], bl
    inc rsi
    loop .loop_pop
.done:
    pop rbx
    mov rsp, rbp
    pop rbp
    ret