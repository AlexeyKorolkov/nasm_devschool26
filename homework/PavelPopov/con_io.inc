%define stdin 0
%define stdout 1
%define stderr 2

%macro sys_write 3
mov rax, 1
mov rdi, %1 ; descriptor
mov rsi, %2 ; ptr to write
mov rdx, %3 ; len data
syscall
%endmacro

%macro sys_read 3
mov rax, 0
mov rdi, %1 ; descriptor
mov rsi, %2 ; data ptr
mov rdx, %3 ; bytes
syscall
%endmacro

section .data

section .text

