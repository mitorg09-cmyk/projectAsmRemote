global _start

section .bss
inpBuff resb 65536 ; Буфер для ввода через сискол
outBuff resb 65536 ; Буфер для вывода через сискол
counTable resq 256 ; Ассоциативная таблица счетчиков
codeTable resq 256 ; Неравномерные коды

section .data
fName db "test.txt" ; Тестовый вариант, потом через аргумент программы

section .text
%macro OpenFile 1 ; Возврат - в RAX файловый дескриптор, ПОРТИТ RCX, R11
    mov eax, 2
    mov rdi, %1
    mov rsi, 0
    mov edx, 0
    syscall
%endmacro

%macro Read65KB ; Возврат в RAX - кол-во прочитанных байтов, ПОРТИТ RCX, R11, В RDI ДОЛЖЕН лежать ф. дескриптор
    mov eax, 0
    mov rsi, inpBuff
    mov edx, 65536
    syscall
%endmacro

%macro Write65KB ; Возврат в RAX - сколько байт записано, ПОРТИТ RCX, R11, В RDI ДОЛЖЕН лежать ф. дескриптор
    mov eax, 1
    mov rsi, outBuff
    mov edx, 65536
    syscall
%endmacro

%macro CloseFile ; ПОРТИТ RCX, R11, В RDI ДОЛЖЕН лежать ф. дескриптор
    mov eax, 3
    syscall
%endmacro

_start:
    

_final:
    mov rax, 60
    syscall
