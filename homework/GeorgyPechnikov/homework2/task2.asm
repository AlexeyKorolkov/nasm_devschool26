global _start

section .data
    message db "hello world", 10
    length equ $ - message
    filename db "out.txt", 0
    message_failed_open db `\033[31m Failed to open file \033[0m`, 10        ; \033[31m <text> \033[0m - красный текст
    length_fo equ $ - message_failed_open
    message_failed_write db `\033[31m Failed to write in file \033[0m`, 10
    length_fw equ $ - message_failed_write
    message_failed_close db `\033[31m Failed to close file \033[0m`, 10
    length_fc equ $ - message_failed_close

section .text
_start:
    mov rax, 2                   ; 2 - номер системного вызова open
    mov rdi, filename            ; передали название файла
    mov rsi, 1                   ; поставили флаг на запись, файл НЕ создается автоматически
    syscall 

    cmp rax, 0                   ; сравнили fd который вернул open с 0
    jl open_error                ; если результат < 0 то переходим к метке ошибке открытия

    mov rbx, rax                 ; сохранили fd из rax
    
    mov rax, 1                   ; 1 - номер системного вызова write
    mov rdi, rbx                 ; rbx - fd файла
    mov rsi, message             ; адрес строки для записи
    mov rdx, length              ; кол-во байт
    syscall

    cmp rax, 0                   ; сравнили результат записи с 0
    jl write_error               ; переходим к метке ошибки записи

    mov rax, 3                   ; 3 - номер системного вызова close
    mov rdi, rbx                 ; rbx - fd файла
    syscall

    cmp rax, 0                   ; сравнили результат записи с 0
    jl close_error               ; переходим к метке ошибки закрытия
    
    mov rax, 60                  ; 60 - номер системного вызова exit
    mov rdi, 0                   ; успешное завершение программы
    syscall

open_error:
    mov rax, 1                   ; 1 - номер системного вызова write
    mov rdi, 2                   ; 2 - fd стандартного вызова stderr
    mov rsi, message_failed_open
    mov rdx, length_fo
    syscall

    jmp exit_with_error

write_error:
    mov rax, 1
    mov rdi, 2
    mov rsi, message_failed_write
    mov rdx, length_fw
    syscall

    jmp exit_with_error

close_error:
    mov rax, 1
    mov rdi, 2
    mov rsi, message_failed_close
    mov rdx, length_fc
    syscall

    jmp exit_with_error

exit_with_error:
    mov rax, 60
    mov rdi, 1                    ; завершение программы с ошибкой
    syscall
