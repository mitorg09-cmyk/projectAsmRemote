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

%macro Read65KB 0 ; Возврат в RAX - кол-во прочитанных байтов, ПОРТИТ RCX, R11, В RDI ДОЛЖЕН лежать ф. дескриптор
    mov eax, 0
    mov rsi, inpBuff
    mov edx, 65536
    syscall
%endmacro

%macro Write65KB 0 ; Возврат в RAX - сколько байт записано, ПОРТИТ RCX, R11, В RDI ДОЛЖЕН лежать ф. дескриптор
    mov eax, 1
    mov rsi, outBuff
    mov edx, 65536
    syscall
%endmacro

%macro CloseFile 0 ; ПОРТИТ RCX, R11, В RDI ДОЛЖЕН лежать ф. дескриптор
    mov eax, 3
    syscall
%endmacro


_start:
    OpenFile fName
    mov rdi, rax ; descriptor

xor r8, r8
countingLoop:
    Read65KB ; rax = true byte count
    cmp eax, 0
    jle finishTable

    xor edx, edx
    xor ecx, ecx
    count65KB:
        mov rbx, qword [inpBuff + edx]
        mov cl, 8
        count:
            mov r8b, bl
            add qword [counTable + r8 * 8], 1
            shr rbx, 8
            add edx, 1
            sub cl, 1
            
            cmp edx, eax
            jge countingLoop

            cmp cl, 0
            jle count65KB

            jmp count
finishTable:
CloseFile



xor rdi, rdi
_final:
    mov rax, 60
    syscall
