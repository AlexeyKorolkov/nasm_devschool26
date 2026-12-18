SYS_READ equ 0
SYS_WRITE equ 1
SYS_EXIT equ 60

STDIN equ 0
STDOUT equ 1
STDERR equ 2

EXIT_FAIL equ 1
MAX_INPUT equ 128

section .data
    error_read_message db 27, "[31m Ошибка чтения с клавиатуры", 27, "[0m", 10
    error_read_length equ $ - error_read_message

    error_print_message db 27, "[31m Ошибка вывода в консоль", 27, "[0m", 10
    error_print_length equ $ - error_print_message

    error_int_message db 27, "[31m Ошибка преобразования строки в число", 27, "[0m", 10
    error_int_length equ $ - error_int_message

section .text
error:
    mov rax, SYS_WRITE
    mov rdx, rsi              ; 3 аргумент write: длина
    mov rsi, rdi              ; 2 аргумент write: адрес
    mov rdi, STDERR           ; 1 аргумент write: stderr
    syscall

    mov rax, SYS_EXIT
    mov rdi, EXIT_FAIL
    syscall

print:
    push rbp
    mov rbp, rsp

    mov rax, SYS_WRITE
    mov rdx, rsi              ; длина
    mov rsi, rdi              ; адрес
    mov rdi, STDOUT           ; stdout
    syscall

    test rax, rax             ; проверяем на ошибку
    jl .error

    leave
    ret

.error:
    mov rdi, error_print_message
    mov rsi, error_print_length
    call error

read:
    push rbp
    mov rbp, rsp

    mov rax, SYS_READ
    mov rdx, rsi              ; макс. длина
    mov rsi, rdi              ; буфер
    mov rdi, STDIN
    syscall

    test rax, rax             ; проверяем на ошибку
    jl .error

    test rax, rax             ; ничего не ввели?
    jz .done                  ; если ничего не ввели, то выходим

    mov rdx, rax
    dec rdx                   ; индекс последнего символа
    cmp byte [rsi + rdx], 10  ; это '\n'?
    jne .done
    dec rax                   ; убираем '\n' из длины

.done:
    leave
    ret

.error:
    mov rdi, error_read_message
    mov rsi, error_read_length
    call error

str_to_int:
    push rbp
    mov rbp, rsp

    xor rax, rax              ; результат
    xor rcx, rcx              ; индекс в строке
    xor r8, r8                ; флаг знака: 0=плюс, 1=минус

    test rsi, rsi             ; пустая строка?
    jz .error

    xor r9, r9
    mov r9b, [rdi]            ; первый символ
    cmp r9b, '-'
    jne .plus                 ; если не минус, то проверяем на плюс
    mov r8, 1                 ; если у нас минус ставим знак соответсвующий
    inc rcx                   ; ставим индекс = 1
    jmp .check                ; проверяем что после знака есть цифры

.plus:
    cmp r9b, '+'
    jne .loop                 ; если не стоит знак плюса идем сразу в цикл
    inc rcx                   ; пропускаем плюс

.check:
    cmp rcx, rsi
    jge .error                ; был только знак

.loop:
    cmp rcx, rsi
    jge .finish               ; дошли до коцна строки

    xor r9, r9
    mov r9b, [rdi + rcx]      ; текущий символ
    cmp r9b, '0'
    jl .error                 ; меньше '0' значит не цифра
    cmp r9b, '9'
    jg .error                 ; больше '9' значит не цифра

    sub r9b, '0'              ; символ -> цифра
    imul rax, rax, 10         ; rax *= 10
    add rax, r9               ; rax += цифра
    inc rcx                   ; переходим на следующий символ
    jmp .loop

.finish:
    test r8, r8               ; был минус?
    jz .done                  ; если не минус, то оставляем как есть
    neg rax                   ; если был минус, то меняем знак

.done:
    leave
    ret

.error:
    mov rdi, error_int_message
    mov rsi, error_int_length
    call error

int_to_str:
    push rbp
    mov rbp, rsp

    mov rax, rdi              ; число
    xor rcx, rcx              ; длина строки

    test rax, rax
    jns .positive             ; если >= 0, то пропускам знак
    mov byte [rsi], '-'       ; иначе добавляем минус
    inc rsi                   ; сдвигаем указатель на следующий байт
    inc rcx                   ; длина += 1
    neg rax                   ; делаем число положительным

.positive:
    test rax, rax
    jnz .int_not_zero         ; если не 0, то извлекаем цифры
    mov byte [rsi], '0'       ; число равно нулю, значит пишем '0'
    inc rcx                   ; длина += 1
    jmp .done

.int_not_zero:
    mov r10, 10               ; делитель
    xor r9, r9                ; сколько цифр положили в стек

.push_loop:
    xor rdx, rdx              ; обнуляем старшую часть делимого
    div r10                   ; rax=частное, rdx=остаток
    add dl, '0'               ; остаток переводим в символ
    push rdx                  ; сохраняем цифру в стек
    inc r9                    ; счетчик += 1
    test rax, rax             ; проверяем частно на 0
    jnz .push_loop            ; если не 0, значит ещё остались цифры

.pop_loop:
    pop rdx                   ; достаём цифры в обратном порядке
    mov [rsi], dl             ; записали в буфер
    inc rsi                   ; сдвинули указатель
    inc rcx                   ; длина += 1
    dec r9                    ; счетчик -= 1
    jnz .pop_loop             ; пока счетчик не 0

.done:
    mov rax, rcx              ; возвращаем длину строки
    leave
    ret