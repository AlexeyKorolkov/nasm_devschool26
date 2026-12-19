%ifndef CON_IO_INC           ; защита от повторного включения
%define CON_IO_INC

%define CI_SYS_READ   0       ; номер syscall read
%define CI_SYS_WRITE  1       ; номер syscall write
%define CI_SYS_EXIT   60      ; номер syscall exit
%define CI_STDIN      0       ; дескриптор stdin
%define CI_STDOUT     1       ; дескриптор stdout
%define CI_STDERR     2       ; дескриптор stderr
%define CI_MAX_CHARS  128     ; максимум символов в строке (по заданию)
%define CI_READ_LIMIT (CI_MAX_CHARS + 1)  ; читаем 128 символов + возможный '\n'
%define CI_INT64_MAX  0x7FFFFFFFFFFFFFFF  ; максимальное знаковое qword
%define CI_INT64_MAG  0x8000000000000000  ; |INT64_MIN| (2^63)

section .rodata
ci_esc_red:       db 27, "[31m"               ; ANSI: включить красный цвет
ci_esc_red_len    equ $ - ci_esc_red          ; длина = 5
ci_esc_reset:     db 27, "[0m"                ; ANSI: сбросить цвет
ci_esc_reset_len  equ $ - ci_esc_reset        ; длина = 4
ci_nl_reset:      db 10, 27, "[0m"            ; '\n' + сброс цвета
ci_nl_reset_len   equ $ - ci_nl_reset         ; длина = 5
ci_nl:            db 10, 0                    ; одиночный '\n' для PRINTLN

section .text                              ; далее - код библиотеки

con_io_strlen:
        push    rbp                         ; строим стековый кадр
        mov     rbp, rsp
        xor     rax, rax                    ; rax = счётчик длины = 0
.loop:  cmp     byte [rdi + rax], 0         ; достигли конца строки?
        je      .done                       ; да - выход
        inc     rax                         ; нет - увеличили счётчик
        jmp     .loop
.done:  leave                               ; разобрать стековый кадр
        ret                                 ; rax = длина


con_io_write_all:
        push    rbp                         ; строим стековый кадр
        mov     rbp, rsp
        sub     rsp, 32                     ; место под локальные переменные
%define ci_wa_fd   qword [rbp-8]            ; дескриптор файла
%define ci_wa_ptr  qword [rbp-16]           ; текущий указатель записи
%define ci_wa_left qword [rbp-24]           ; сколько байт осталось записать
        test    rdx, rdx                    ; проверка: длина 0 или указатели 0?
        jz      .ok                         ; длина 0 - нечего писать, успех
        test    rsi, rsi                    ; нулевой указатель буфера?
        jz      .err                        ; это ошибка
        mov     ci_wa_fd, rdi               ; сохраняем параметры в локальные
        mov     ci_wa_ptr, rsi              ; переменные (регистры будут заняты)
        mov     ci_wa_left, rdx
.loop:  cmp     ci_wa_left, 0               ; всё уже записано?
        je      .ok                         ; да - успех
        mov     rax, CI_SYS_WRITE           ; rax = номер syscall write
        mov     rdi, ci_wa_fd               ; rdi = дескриптор
        mov     rsi, ci_wa_ptr              ; rsi = текущая позиция буфера
        mov     rdx, ci_wa_left             ; rdx = сколько осталось
        syscall                             ; вызов ядра; rax = записано байт
        test    rax, rax                    ; rax < 0 - ошибка записи?
        js      .err                        ; да - ошибка
        jz      .err                        ; write вернул 0 при left>0 - зацикливание, ошибка
        add     ci_wa_ptr, rax              ; сдвинули указатель на записанное
        sub     ci_wa_left, rax             ; уменьшили остаток
        jmp     .loop                       ; повторяем, пока не запишем всё
.ok:    xor     rax, rax                    ; код возврата 0 (успех)
        jmp     .ret
.err:   mov     rax, -1                     ; код возврата -1 (ошибка)
.ret:  leave                               ; разобрать стековый кадр
        ret

print:
        push    rbp                         ; строим стековый кадр
        mov     rbp, rsp
        test    rdi, rdi                    ; защита от нулевого указателя
        jz      .err
        call    con_io_strlen               ; rax = длина строки
        mov     rdx, rax                    ; rdx = длина (3 аргумент)
        mov     rsi, rdi                    ; rsi = буфер (2 аргумент)
        mov     rdi, CI_STDOUT             ; rdi = fd = 1 (stdout)
        call    con_io_write_all            ; rax: 0 / -1
        jmp     .ret
.err:   mov     rax, -1
.ret:   leave                               ; разобрать стековый кадр
        ret

print_error:
        push    rbp                         ; строим стековый кадр
        mov     rbp, rsp
        sub     rsp, 16                     ; место под локальную переменную
%define ci_pe_msg qword [rbp-8]             ; сохранённый указатель на сообщение
        test    rdi, rdi                    ; защита от нулевого указателя
        jz      .err
        mov     ci_pe_msg, rdi              ; сохранили сообщение в локальную
        mov     rdi, CI_STDERR             ; fd = stderr
        lea     rsi, [rel ci_esc_red]      ; адрес эскейп-последовательности
        mov     rdx, ci_esc_red_len        ; её длина
        call    con_io_write_all            ; rax: 0 / -1
        test    rax, rax                    ; проверка результата syscall
        js      .err                       ; при ошибке дальше продолжать нет смысла
        mov     rdi, ci_pe_msg             ; rdi = адрес сообщения (strlen
        call    con_io_strlen               ; принимает строку в RDI!)
        mov     rdx, rax                    ; rdx = длина сообщения
        mov     rsi, ci_pe_msg             ; rsi = буфер для write
        mov     rdi, CI_STDERR             ; rdi = fd = 2 (stderr)
        call    con_io_write_all            ; rax: 0 / -1
        test    rax, rax                    ; проверка результата syscall
        js      .err
        mov     rdi, CI_STDERR             ; fd = stderr
        lea     rsi, [rel ci_nl_reset]     ; адрес "\n" + сброс цвета
        mov     rdx, ci_nl_reset_len       ; длина = 5
        call    con_io_write_all            ; rax: 0 / -1
        jmp     .ret
.err:   mov     rax, -1
.ret:  leave                               ; разобрать стековый кадр
        ret

read:
        push    rbp                         ; строим стековый кадр
        mov     rbp, rsp
        sub     rsp, 32                     ; место под локальные переменные
%define ci_rd_buf   qword [rbp-8]           ; указатель на буфер пользователя
%define ci_rd_cnt   qword [rbp-16]          ; число прочитанных символов
%define ci_rd_ch    byte [rbp-24]           ; текущий прочитанный байт
        test    rdi, rdi                    ; защита от нулевого указателя
        jz      .read_err
        mov     ci_rd_buf, rdi              ; сохранили буфер
        mov     ci_rd_cnt, 0                ; прочитано 0 символов
        mov     rax, CI_SYS_READ           ; rax = номер syscall read
        xor     rdi, rdi                    ; rdi = fd = 0 (stdin)
        lea     rsi, [rbp-24]               ; rsi = адрес байта ch в кадре
        mov     rdx, 1                      ; rdx = читаем 1 байт
        syscall                             ; rax = число прочитанных байт
        test    rax, rax                    ; rax < 0 - ошибка syscall?
        js      .read_err                   ; да - код -1
        jz      .eof                        ; rax = 0 - конец файла (EOF)
        ; rax = 1: очередной байт в ci_rd_ch
        cmp     ci_rd_ch, 10                ; байт == '\n'?
        je      .eol                        ; да - строка закончилась
        cmp     ci_rd_ch, 13                ; байт == '\r'? (ввод CRLF)
        je      .loop                       ; да - просто пропустить его
        cmp     ci_rd_cnt, CI_MAX_CHARS    ; уже накопили 128 символов?
        jae     .too_long                   ; да, а строка ещё не кончилась
        mov     rcx, ci_rd_buf              ; rcx = буфер
        movzx   rax, ci_rd_ch               ; rax = прочитанный байт
        mov     rdx, ci_rd_cnt              ; rdx = текущая позиция
        mov     [rcx + rdx], al             ; buf[cnt] = ch
        inc     ci_rd_cnt                   ; cnt++
        jmp     .loop                       ; читаем следующий байт
.eol:   mov     rcx, ci_rd_buf              ; rcx = буфер
        mov     rax, ci_rd_cnt              ; rax = длина строки
        mov     byte [rcx + rax], 0         ; дописываем завершающий 0
        xor     rax, rax                    ; код 0 - успех
        jmp     .ret
.eof:   ; read вернул 0: конец файла
        cmp     ci_rd_cnt, 0                ; было что-то прочитано раньше?
        je      .eof_err                    ; нет - чистый EOF, код -3
        mov     rcx, ci_rd_buf              ; да - строка без завершающего '\n'
        mov     rax, ci_rd_cnt              ; принимаем её как есть
        mov     byte [rcx + rax], 0         ; дописываем завершающий 0
        xor     rax, rax                    ; код 0 - успех
        jmp     .ret
.too_long:
        ; строка длиннее 128 символов: дочитываем и выбрасываем её остаток
        ; (до '\n' или EOF), чтобы мусор не попал в следующий вызов read
.drain: mov     rax, CI_SYS_READ           ; read(0, &ch, 1)
        xor     rdi, rdi                    ; fd = stdin
        lea     rsi, [rbp-24]                ; адрес байта ch в кадре
        mov     rdx, 1                      ; 1 байт
        syscall                             ; rax = прочитано
        test    rax, rax                    ; EOF или ошибка - сброс закончен
        jle     .too_long_ret
        cmp     ci_rd_ch, 10                ; нашли '\n' - остаток сброшен?
        jne     .drain                      ; нет - читаем дальше
.too_long_ret:
        mov     rax, -2                     ; код: строка слишком длинная
        jmp     .ret
.read_err:
        mov     rax, -1                     ; код: ошибка syscall read
        jmp     .ret
.eof_err:
        mov     rax, -3                     ; код: конец файла
        jmp     .ret
.ret:  leave                               ; разобрать стековый кадр
        ret

str_to_int:
        push    rbp                         ; строим стековый кадр
        mov     rbp, rsp
        sub     rsp, 32                     ; место под локальные переменные
%define ci_si_mag   qword [rbp-8]           ; накопленная величина (без знака)
%define ci_si_limit qword [rbp-16]          ; максимально допустимая величина
%define ci_si_neg   qword [rbp-24]          ; 1, если число отрицательное
        test    rdi, rdi                    ; защита от нулевого указателя
        jz      .empty
        test    rsi, rsi                    ; защита от нулевого указателя
        jz      .empty
        cmp     byte [rdi], 0              ; пустая строка?
        je      .empty                      ; да - код -2
        mov     ci_si_neg, 0                ; по умолчанию число >= 0
        mov     ci_si_mag, 0                ; величина пока 0
        mov     rax, CI_INT64_MAX           ; лимит для положительных: 2^63-1
        mov     ci_si_limit, rax           ; (через регистр: у mov [mem],imm
                                            ; нет кодировки imm64 - только imm32)
        cmp     byte [rdi], '-'            ; первый символ - минус?
        jne     .plus                       ; нет - проверим плюс
        mov     ci_si_neg, 1                ; запомнили отрицательность
        mov     rax, CI_INT64_MAG           ; лимит для отрицательных: 2^63
        mov     ci_si_limit, rax           ; |INT64_MIN|, тоже через регистр
        inc     rdi                         ; пропустили '-'
        jmp     .digits
.plus:  cmp     byte [rdi], '+'            ; первый символ - плюс?
        jne     .digits                     ; нет - начинаем с цифр
        inc     rdi                         ; пропустили '+'
.digits:
        cmp     byte [rdi], 0              ; после знака сразу конец?
        je      .empty                      ; "-" или "+" - не число, код -2
.loop:  movzx   rcx, byte [rdi]            ; rcx = очередной символ
        cmp     rcx, 0                     ; конец строки - число собрано?
        je      .done
        sub     rcx, '0'                   ; rcx = символ - '0' (код цифры)
        cmp     rcx, 9                     ; это цифра 0..9?
        ja      .invalid                   ; нет - некорректный символ, код -1
        ; --- проверка переполнения: mag*10 + цифра <= limit ---
        mov     rax, ci_si_limit           ; rax = лимит
        sub     rax, rcx                   ; rax = limit - цифра (беззнаково)
        xor     rdx, rdx                   ; очистить старшую часть делимого
        mov     r10, 10                     ; делитель = 10
        div     r10                         ; rax = (limit - цифра) / 10
        cmp     ci_si_mag, rax             ; mag больше допустимого?
        ja      .overflow                  ; да - будет переполнение, код -3
        mov     rax, ci_si_mag             ; rax = текущая величина
        imul    rax, rax, 10               ; rax = mag * 10
        add     rax, rcx                   ; rax = mag*10 + цифра
        mov     ci_si_mag, rax             ; сохранили новую величину
        inc     rdi                         ; следующий символ
        jmp     .loop
.done:  mov     rax, ci_si_mag             ; rax = собранная величина
        cmp     ci_si_neg, 0               ; число отрицательное?
        je      .store                      ; нет - просто сохраняем
        neg     rax                         ; да - меняем знак (для величины
                                            ; 2^63 даст INT64_MIN корректно)
.store: mov     [rsi], rax                 ; записали результат по указателю
        xor     rax, rax                    ; код 0 - успех
        jmp     .ret
.invalid:
        mov     rax, -1                     ; код: некорректные символы
        jmp     .ret
.empty: mov     rax, -2                     ; код: пустая строка
        jmp     .ret
.overflow:
        mov     rax, -3                     ; код: переполнение
.ret:  leave                               ; разобрать стековый кадр
        ret

int_to_str:
        push    rbp                         ; строим стековый кадр
        mov     rbp, rsp
        sub     rsp, 48                     ; место под локальные переменные
%define ci_is_val  qword [rbp-8]           ; рабочая величина числа
%define ci_is_neg  qword [rbp-16]          ; 1, если число отрицательное
%define ci_is_p    qword [rbp-24]           ; указатель записи (с конца буфера)
%define ci_is_buf  qword [rbp-32]           ; адрес буфера пользователя
        test    rsi, rsi                    ; защита от нулевого указателя
        jz      .bad
        mov     ci_is_buf, rsi              ; сохранили буфер
        mov     ci_is_neg, 0                ; по умолчанию число >= 0
        mov     rax, rdi                    ; rax = число
        test    rax, rax                    ; число отрицательное?
        jns     .positive                   ; нет - работаем с ним напрямую
        mov     ci_is_neg, 1                ; запомнили знак
        neg     rax                         ; rax = величина числа;
                                            ; для INT64_MIN neg даёт 2^63,
                                            ; что корректно как беззнаковое
.positive:
        mov     ci_is_val, rax               ; рабочая величина
        mov     rax, ci_is_buf              ; rax = буфер
        add     rax, 19                     ; последняя цифра пишется в buf[19]
        mov     ci_is_p, rax                ; указатель записи
.digits:
        mov     rax, ci_is_val              ; rax = текущая величина
        xor     rdx, rdx                    ; очистить старшую часть делимого
        mov     r10, 10                     ; делитель = 10
        div     r10                         ; rax = val/10, rdx = val%10
        mov     ci_is_val, rax              ; сохранили частное
        add     dl, '0'                     ; остаток = код цифры
        mov     rcx, ci_is_p                ; rcx = указатель записи
        mov     [rcx], dl                   ; записали цифру
        dec     ci_is_p                     ; сдвинули указатель влево
        cmp     ci_is_val, 0                ; величина обнулилась?
        jne     .digits                     ; нет - следующая цифра
        cmp     ci_is_neg, 0                ; число было отрицательным?
        je      .copy                       ; нет - переписываем в начало
        mov     rcx, ci_is_p                ; rcx = указатель записи
        mov     byte [rcx], '-'            ; дописали минус
        dec     ci_is_p                     ; сдвинули указатель влево
.copy:  ; переписываем цифры из [p+1 .. buf+19] в начало буфера
        mov     rcx, ci_is_buf              ; rcx = куда пишем (dst)
        mov     rdx, ci_is_p                ; rdx = p
        inc     rdx                         ; rdx = p+1 (откуда, src)
        mov     rax, ci_is_buf              ; rax = буфер
        add     rax, 20                     ; rax = buf+20 (конец копирования)
.copy_loop:
        cmp     rdx, rax                    ; src достиг конца?
        jge     .copy_done                  ; да - всё переписали
        movzx   r8, byte [rdx]             ; r8 = байт-источник
        mov     [rcx], r8b                  ; записали в приёмник
        inc     rcx                         ; dst++
        inc     rdx                         ; src++
        jmp     .copy_loop
.copy_done:
        mov     byte [rcx], 0              ; завершили C-строку нулём
        sub     rcx, ci_is_buf              ; rcx = длина строки
        mov     rax, rcx                    ; rax = длина - код возврата >= 1
        jmp     .ret
.bad:   mov     rax, -1                     ; код: нулевой указатель
.ret:  leave                               ; разобрать стековый кадр
        ret

%macro PRINT 1
    %ifstr %1                               ; аргумент - строковый литерал?
        [section .rodata]                   ; кладём строку в .rodata
%%str:  db %1, 0                            ; литерал + завершающий 0
        __SECT__                            ; вернуться в прежнюю секцию
        lea     rdi, [rel %%str]            ; rdi = адрес строки
    %else                                   ; аргумент - метка данных
        lea     rdi, [rel %1]               ; rdi = адрес по метке
    %endif
        call    print                       ; вывод (rax: 0 / -1)
%endmacro

%macro PRINTLN 1
    %ifstr %1
        [section .rodata]
%%str:  db %1, 10, 0                        ; литерал + '\n' + 0
        __SECT__
        lea     rdi, [rel %%str]
        call    print
    %else
        lea     rdi, [rel %1]
        call    print
        lea     rdi, [rel ci_nl]            ; отдельная строка "\n" из .rodata
        call    print
    %endif
%endmacro

%macro PRINT_ERR 1
    %ifstr %1
        [section .rodata]
%%str:  db %1, 0
        __SECT__
        lea     rdi, [rel %%str]
    %else
        lea     rdi, [rel %1]
    %endif
        call    print_error                 ; красным цветом в stderr
%endmacro

%macro READ 1
        lea     rdi, [rel %1]               ; rdi = адрес буфера
        call    read                         ; rax: 0 / -1 / -2 / -3
%endmacro

%macro STR_TO_INT 2
        lea     rdi, [rel %1]               ; rdi = адрес строки
        lea     rsi, [rel %2]               ; rsi = адрес переменной-результата
        call    str_to_int                  ; rax: 0 / -1 / -2 / -3
%endmacro

%macro INT_TO_STR 2
        mov     rdi, %1                     ; rdi = число
        lea     rsi, [rel %2]               ; rsi = буфер (>= 21 байт)
        call    int_to_str                  ; rax: длина / -1
%endmacro

%macro EXIT 1
        mov     rdi, %1                     ; rdi = код возврата
        mov     rax, CI_SYS_EXIT           ; rax = номер syscall exit
        syscall                             ; завершить процесс
%endmacro

%endif ; CON_IO_INC