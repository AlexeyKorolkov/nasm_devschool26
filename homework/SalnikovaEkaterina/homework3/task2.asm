%include "con_io.inc"

global _start

section .data

    numbers    dq 1, 2, 3, 5, 0, 6, 3, 1   ; тот же массив, что в примере
    num_size   equ 8                       ; размер одного числа
    array_len  equ ($-numbers)/num_size    ;длина массива

    msg_result db "Результат: ", 0         ; заголовок вывода
    msg_empty  db "массив пустой - искать максимум не в чем", 0

section .bss

    result_str resb 21                     ; буфер под строку с максимумом

section .text

_start:
    mov  rdi, numbers           ; rdi - указатель на массив
    mov  rsi, array_len         ; rsi - длина
    call find_max               ; rax = наибольший элемент массива

    mov  rdi, rax               ; rdi = число, которое превращаем в строку
    mov  rsi, result_str        ; rsi = буфер под строку
    call int_to_str             ; превращаем максимум в строку

    print msg_result            ; печатаем "Результат: "
    print result_str            ; печатаем сам максимум
    print newline               ; перевод строки

    mov  rax, 60                ; 60 - номер системного вызова exit
    xor  rdi, rdi               ; код возврата 0 - успешное завершение
    syscall

find_max:
    push rbp                    ; строим стековый фрейм
    mov  rbp, rsp
    sub  rsp, 24                ; место под три локальные переменные

    %define array_ptr qword [rbp-8]     ; адрес массива
    %define cur_max   qword [rbp-16]    ; текущий максимум
    %define index     qword [rbp-24]    ; индекс очередного элемента

    cmp  rsi, 0                 ; проверяем, что массив не пустой
    jne  .not_empty
    mov  rdi, msg_empty         ; пустой - сообщаем об ошибке и выходим
    call error_exit

.not_empty:
    mov  array_ptr, rdi         ; запоминаем адрес массива
    mov  rax, [rdi]             ; максимум пока считаем равным
    mov  cur_max, rax           ; первому элементу массива
    mov  index, 1               ; сравнивать начинаем со второго элемента

.loop:                          ; идём по массиву слева направо
    cmp  index, rsi             ; дошли до конца массива?
    jge  .done                  ; да - выходим из цикла
    mov  rax, array_ptr         ; rax = адрес массива
    mov  rcx, index             ; rcx = индекс очередного элемента
    mov  rdx, [rax + rcx*8]     ; rdx = очередной элемент (8 байт на элемент)
    cmp  rdx, cur_max           ; он больше текущего максимума?
    jle  .next                  ; нет - смотрим следующий элемент
    mov  cur_max, rdx           ; да - запоминаем новый максимум
.next:
    inc  index                  ; переходим к следующему элементу
    jmp  .loop

.done:
    mov  rax, cur_max           ; возвращаем максимум в rax
    leave                       ; закрываем стековый фрейм
    ret
