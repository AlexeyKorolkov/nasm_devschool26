%include "../con_io.inc"

global _start

%define local_max   qword [rbp - 8]
%define local_index qword [rbp - 16]

section .data
    numbers dq 1, 2, 3, 5, 0, 6, 3, 1
    count equ ($ - numbers) / 8

    prefix db 'Maximum: '
    prefix_len equ $ - prefix

    newline db 10

    empty_msg db 27, '[31m', 'Error: array is empty', 27, '[0m', 10
    empty_msg_len equ $ - empty_msg

section .bss
    result_buffer resb 32

section .text
_start:
    push qword count
    mov rax, numbers
    push rax
    call max_array
    add rsp, 16

    mov r12, rax
    mov rax, result_buffer
    push rax
    push r12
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

max_array:
    push rbp
    mov rbp, rsp
    sub rsp, 16

    mov r8, [rbp + 16]
    mov r9, [rbp + 24]

    test r9, r9
    jz .empty

    mov rax, [r8]
    mov local_max, rax
    mov local_index, 1

.loop:
    mov r10, local_index
    cmp r10, r9
    jae .done

    mov rax, [r8 + r10 * 8]
    cmp rax, local_max
    jle .next

    mov local_max, rax

.next:
    inc local_index
    jmp .loop

.done:
    mov rax, local_max
    mov rsp, rbp
    pop rbp
    ret

.empty:
    push qword empty_msg_len
    mov rax, empty_msg
    push rax
    call _fatal