%include "../con_io.inc"

global _start

section .data
    msg_first db "Введите первое число: ", 0
    msg_second db "Введите второе число: ", 0
    msg_result db "Результат: ", 0
    msg_overflow db "переполнение при сложении.", 0
    newline db 10, 0

section .bss
    num1 resq 1                     ; сюда сохраним первое число, чтобы не затёрлось при втором вводе
    result_buf resb 32              ; буфер для перевода итоговой суммы в строку

section .text

_start:
    ; Ввод первого числа
    IO_PRINT msg_first              ; выводим приглашение на экран

    call read                       ; читаем строку с клавиатуры (адрес вернется в rax)
    mov rdi, rax                    ; передаем адрес строки в str_to_int
    call str_to_int                 ; переводим первую строку в число (результат в rax)
    mov [num1], rax                 ; сохраняем первое число в память

    ; Ввод второго числа
    IO_PRINT msg_second             ; просим ввести второе число

    call read                       ; читаем вторую строку
    mov rdi, rax                    ; передаем адрес второй строки
    call str_to_int                 ; переводим в число (теперь в rax второе число)

    ; Сложение
    add rax, [num1]                 ; складываем второе число с первым из памяти
    jo .overflow                    ; если сумма не влезла в знаковый qword - прыгаем на ошибку

    ; Преобразование результата в строку
    mov rdi, rax                    ; первым аргументом кладем полученную сумму
    lea rsi, [result_buf]           ; вторым аргументом передаем адрес буфера под строку
    call int_to_str                 ; превращаем число в текст

    ; Вывод результата
    IO_PRINT msg_result             ; печатаем "Результат: "
    IO_PRINT result_buf             ; печатаем саму сумму
    IO_PRINT newline                ; переводим строку

    ; Завершение программы
    mov eax, 60                     ; номер системного вызова exit
    xor edi, edi                    ; код возврата 0 (всё прошло успешно)
    syscall

.overflow:
    mov rdi, msg_overflow           ; передаем текст ошибки в fail_exit из con_io.inc
    jmp fail_exit                   ; выводим красным в stderr и завершаем программу
