global _start

struc point ; Узел дерева
    .isLeaf db 1 ; Если лист
    .zeroWay dd 1 ; Указатель на левый узел, если не лист
    .oneWay dd 1 ; Уазатель на правый узел, если не лист
    .symbol db 1 ; Символ, если лист
    .priority dq 1 ; Суммарный приоритет
endstruc

section .bss
inpBuff resb 65536 ; Буфер для ввода через сискол
outBuff resb 65536 ; Буфер для вывода через сискол
counTable resq 256 ; Ассоциативная таблица счетчиков
codeTable resq 256 ; Неравномерные коды
workingTree resd 256 ; Рабочий массив для построения дерева, внутри - 4-х байтовые смещения относительно treeSpaceBase
treeSpaceBase resb 524288 ; 4КБ * 128 - буфер для размещения дерева, адрес узлов вычисляется относительно этой метки

section .data
fName db "test.txt", 0 ; Тестовый вариант, потом через аргумент программы
byteCount dq 0 ; Отладка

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
    ;mov rsi, inpBuff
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
mov rsi, inpBuff
mov r12, counTable
countingLoop:
    Read65KB ; rax = true byte count
    cmp rax, 0
    jle finishTable

    xor edx, edx
    xor ecx, ecx
    count65KB:
        mov rbx, qword [rsi + rdx]
        mov cl, 8
        count:
            mov r8b, bl
            add qword [r12 + r8 * 8], 1
            shr rbx, 8
            add rdx, 1
            sub cl, 1
            
            cmp rdx, rax
            jge countingLoop

            cmp cl, 0
            jle count65KB

            jmp count
finishTable:
CloseFile

xor edx, edx ; Счетчик смещения относительно treeSpaceBase
xor rsi, rsi ; Счетчик записи в рабочий массив
Loop1:
    xor rax, rax ; Символ
    mov rbx, 18446744073709551615 ; Приоритет символа в rax
    xor ecx, ecx ; Счетчик для пробегания таблицы приоритетов
    mov edi, 1 ; zero-table flag
    findMin:
        cmp qword [counTable + rcx * 8], 0
        je skip
        xor edi, edi

        cmp rbx, [counTable + rcx * 8]
        jbe skip

            mov rbx, qword [counTable + rcx * 8]
            mov rax, rcx

        skip:

        add ecx, 1
        cmp ecx, 256
        jl findMin

    cmp edi, 0
    jg exitLoop1 ; Если вся таблица 0, то все символы уже добавлены в структуры, выпрыгиваем

    mov qword [counTable + rax * 8], 0 ; Обнуляем ячейку таблицы, чтобы не взять ее снова

    mov byte [treeSpaceBase + edx], 1 ; isLeaf
    mov dword [treeSpaceBase + edx + 1], 0 ; zeroPtr
    mov dword [treeSpaceBase + edx + 5], 0 ; onePtr
    mov byte [treeSpaceBase + edx + 9], al ; Symbol
    mov qword [treeSpaceBase + edx + 10], rbx ; Priority

    mov dword [workingTree + rsi], edx ; Заносим значение смещения относительно treeSpaceBase в рабочий массив
    add edx, 18 ; Перепрыгиваем текущую запись
    add rsi, 4 ; Инкрементируем счетчик записи в рабочий массив

    jmp loop1

exitLoop1:

xor rdi, rdi
_final:
    mov rax, 60
    syscall
