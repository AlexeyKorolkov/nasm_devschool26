%include "../con_io.inc"

global _start

section .data
    prompt_a db 'Enter first number: '
    prompt_a_len equ $ - prompt_a

    prompt_b db 'Enter second number: '
    prompt_b_len equ $ - prompt_b

    prefix db 'Result: '
    prefix_len equ $ - prefix

    newline db 10

    overflow_msg db 27, '[31m', 'Error: signed 64-bit addition overflow', 27, '[0m', 10
    overflow_msg_len equ $ - overflow_msg

section .bss
    input_buffer resb 130
    result_buffer resb 32

section .text
_start:
    push qword prompt_a_len
    mov rax, prompt_a
    push rax
    call print
    add rsp, 16

    push qword 128
    mov rax, input_buffer
    push rax
    call read
    add rsp, 16

    push rax
    mov rax, input_buffer
    push rax
    call str_to_int
    add rsp, 16

    mov r12, rax

    push qword prompt_b_len
    mov rax, prompt_b
    push rax
    call print
    add rsp, 16

    push qword 128
    mov rax, input_buffer
    push rax
    call read
    add rsp, 16

    push rax
    mov rax, input_buffer
    push rax
    call str_to_int
    add rsp, 16

    add rax, r12
    jo .overflow

    mov rdx, result_buffer
    push rdx
    push rax
    call int_to_str
    add rsp, 16

    mov r13, rax

    push qword prefix_len
    mov rax, prefix
    push rax
    call print
    add rsp, 16

    push r13
    mov rax, result_buffer
    push rax
    call print
    add rsp, 16

    push qword 1
    mov rax, newline
    push rax
    call print
    add rsp, 16

    mov eax, 60
    xor edi, edi
    syscall

.overflow:
    push qword overflow_msg_len
    mov rax, overflow_msg
    push rax
    call _fatal