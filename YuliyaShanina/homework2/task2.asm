global _start								; делаем метку _start видимой для линковщика

section .data								; секция данных
    filename: db "output.txt", 0					; имя файла, 0 - конец строки
    msg:      db "Hello world", 10					; строка для записи, 10 - перевод строки
    msg_len:  equ $ - msg						; длина строки

    err_msg:  db 27, "[31mError: cannot open file", 27, "[0m", 10  	; 27 - ESC (красный цвет)
    err_len:  equ $ - err_msg           				; длина сообщения об ошибке

section .text               						; секция кода
_start:                     						; точка входа
    mov rax, 2              						; номер системного вызова open
    mov rdi, filename       						; 1-й аргумент: имя файла
    mov rsi, 577            						; 2-й аргумент: флаги (запись+создание+очистка) (1+64+512)
    mov rdx, 420            						; 3-й аргумент: права доступа (0644)
    syscall                 						; выполняем open

    cmp rax, 0              						; проверяем результат
    jl .error               						; если rax < 0, ошибка

    mov rdi, rax            						; 1-й аргумент: дескриптор файла (из rax)
    mov rax, 1              						; номер системного вызова write
    mov rsi, msg            						; 2-й аргумент: строка
    mov rdx, msg_len        						; 3-й аргумент: длина
    syscall                 						; выполняем write

    mov rax, 3              						; номер системного вызова close
    syscall                 						; выполняем close

    mov rax, 60             						; номер системного вызова exit
    mov rdi, 0              						; код успешного завершения
    syscall                 						; выполняем exit

.error:                     						; обработчик ошибки
    mov rax, 1              						; номер системного вызова write
    mov rdi, 2              						; дескриптор stderr
    mov rsi, err_msg        						; строка с ошибкой
    mov rdx, err_len        						; длина
    syscall                 						; выполняем write

    mov rax, 60             						; номер системного вызова exit
    mov rdi, 1              						; код ошибки
    syscall                 						; выполняем exit
