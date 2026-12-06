global _start

section .bss
inpBuff resb 65536 ; Буфер для ввода через сискол
outBuff resb 65536 ; Буфер для вывода через сискол
counTable resq 256 ; Ассоциативная таблица счетчиков
codeTable resq 256 ; Неравномерные коды

section .data
fName db "test.txt" ; Тестовый вариант, потом через аргумент программы

section .text
_start:
    

_final:
    mov rax, 60
    syscall
