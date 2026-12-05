global _start ; делаем метку метку _start видимой извне

section .rodata ; секция констант (только для чтения)
message db "Hello world!", 10 ; строка для вывода на консоль
length equ $ - message

section .text ; объявление секции кода
_start: ; точка входа в программу
mov rax, 1 ; 1 - номер системного вызова функции write
mov rdi, 1 ; 1 - дескриптор файла стандартного вызова stdout
mov rsi, message ; адрес строки для вывод
mov rdx, length ; количество байтов
syscall ; выполняем системный вызов write

cmp rax, length ; сравниваем сколько байтов записано
jne .error ; если записано не всё, то ошибка

mov rax, 60 ; 60 - номер системного вызова exit
xor rdi, rdi ; код возврата 0
syscall ; выполняем системный вызов exit

.error:
mov rax, 60 ; выход
mov rdi, 1 ; код возврата 1
syscall ; выполняем системный вызов exit