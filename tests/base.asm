global _start
section .bss
inpBuff resb 65536
outBuff resb 65536
counTable resq 256
section .data
fName db "testFile.txt"
len equ $ - fName
section .text
_start:
    mov rax, 2
    lea rdi, [rel fName]
    mov rsi, 0
    mov rdx, 0
    syscall

    cmp rax, 0
    jle finishProg

    mov rdi, rax
    mov rax, 0
    mov rsi, inpBuff
    mov rdx, 65536
    syscall

    cmp rax, 0
    jle finishProg

    xor rcx, rcx
loop:
    add [rel inpBuff + rcx], 1
    add rcx, 1
    cmp rcx, rax
    jl loop

    xor rcx, rcx
loop1:
    sub [rel inpBuff + rcx], 1
    add rcx, 1
    cmp rcx, rax
    jl loop1

    mov rdx, rax
    mov rdi, 1
    mov rsi, inpBuff
    mov rax, 1
    syscall


finishProg:
    mov rax, 60
    xor rdi, rdi
    syscall