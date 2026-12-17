%include "../con_io.inc"

global _start
section .data
    msg_input  db "Введите строку: ", 0
    msg_result db "Результат: ", 0

section .bss
    input resb MAX_INPUT + 1

section .text
_start:
    mov rdi, msg_input
    call print
    jc .fail
    mov rdi, input
    call read
    jc .fail
    mov rdi, input
    mov rsi, rax
    call reverse

    mov rdi, msg_result
    call print
    jc .fail
    mov rdi, input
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

; reverse(rdi - строка, rsi - длина)
reverse:
    push rbp
    mov rbp, rsp
    xor rcx, rcx
    mov rdx, rsi
    call .swap

    ; После разворота строки байты внутри каждой буквы UTF-8 тоже перевёрнуты
    xor rdx, rdx
.next:
    mov rcx, rdx
.char:
    cmp rdx, rsi
    jae .done
    mov al, [rdi + rdx]
    inc rdx
    and al, 0xC0
    cmp al, 0x80                    ; продолжение символа UTF-8
    je .char
    push rdx
    call .swap
    pop rdx
    jmp .next
.done:
    leave
    ret

; Разворот участка от rcx до rdx (не включая rdx)
.swap:
    dec rdx
    cmp rcx, rdx
    jge .end
    mov al, [rdi + rcx]
    mov r8b, [rdi + rdx]
    mov [rdi + rcx], r8b
    mov [rdi + rdx], al
    inc rcx
    jmp .swap
.end:
    ret
