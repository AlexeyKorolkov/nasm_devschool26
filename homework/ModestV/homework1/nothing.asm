global _start
section .text
_start:
    mov eax, 60     ; Linux x86-64: номер системного вызова exit
    xor edi, edi    ; Код завершения 0
    syscall
