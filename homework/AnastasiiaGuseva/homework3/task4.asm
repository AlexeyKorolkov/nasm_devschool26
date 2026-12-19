%include "../con_io.inc"

global _start

section .data
    prompt db 'Enter string: '
    prompt_len equ $ - prompt

    prefix db 'Result: '
    prefix_len equ $ - prefix

    newline db 10

section .bss
    input_buffer resb 130
    output_buffer resb 130

section .text
_start:
    push qword prompt_len
    mov rax, prompt
    push rax
    call print
    add rsp, 16

    push qword 128
    mov rax, input_buffer
    push rax
    call read
    add rsp, 16

    mov r12, rax

    mov rax, output_buffer
    push rax

    push r12

    mov rax, input_buffer
    push rax

    call reverse_string
    add rsp, 24

    mov r13, rax

    push qword prefix_len
    mov rax, prefix
    push rax
    call print
    add rsp, 16

    push r13
    mov rax, output_buffer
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

reverse_string:
    push rbp
    mov rbp, rsp
    sub rsp, 16

    mov r8, [rbp + 16]
    mov r9, [rbp + 24]
    mov r10, [rbp + 32]

    mov qword [rbp - 8], 0

.loop:
    mov r11, [rbp - 8]
    cmp r11, r9
    jae .done

    mov rax, r9
    dec rax
    sub rax, r11

    mov dl, [r8 + rax]
    mov [r10 + r11], dl

    inc qword [rbp - 8]
    jmp .loop

.done:
    mov byte [r10 + r9], 0

    mov rax, r9
    mov rsp, rbp
    pop rbp
    ret