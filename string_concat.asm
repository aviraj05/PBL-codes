%macro scall 4
    mov rax, %1
    mov rdi, %2
    mov rsi, %3
    mov rdx, %4
    syscall
%endmacro

section .data
    m1 db 10, "Enter first String: "
    l1 equ $ - m1

    m2 db 10, "Enter second String: "
    l2 equ $ - m2

    m3 db 10, "Concatenated String: "
    l3 equ $ - m3

section .bss
    string1 resb 25
    string2 resb 25
    length1 resb 1
    length2 resb 1
    length3 resb 1
    string3 resb 50

section .text
    global _start
_start:
    scall 1, 1, m1, l1
    scall 0, 0, string1, 25
    dec rax
    mov [length1], al

    scall 1, 1, m2, l2
    scall 0, 0, string2, 25
    dec rax
    mov [length2], al

    ;Calculate total length
    mov al, [length1]
    mov bl, [length2]
    add al, bl
    mov [length3], al

    ; Copy string1 to string3
    mov rsi, string1
    mov rdi, string3
    mov cl, [length1]

string1:
    cmp cl, 0
    je copy2_start
    mov al, [rsi]
    mov [rdi], al
    inc rsi
    inc rdi
    dec cl
    jmp copy1

string2_start:
    ; Copy string2 to string3 after string1
    mov rsi, string2
    mov cl, [length2]

string2:
    cmp cl, 0
    je concat_done
    mov al, [rsi]
    mov [rdi], al
    inc rsi
    inc rdi
    dec cl
    jmp copy2

concat_done:
    mov byte [rdi], 0

    scall 1, 1, m3, l3

    movzx rdx, byte [length3]
    scall 1, 1, string3, rdx

   
    mov rax, 60
    mov rdi, 0
    syscall