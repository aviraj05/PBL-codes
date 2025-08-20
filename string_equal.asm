%macro rw 4
    mov  rax, %1      ; syscall number
    mov  rdi, %2      ; file descriptor
    mov  rsi, %3      ; buffer / address
    mov  rdx, %4      ; length / count
    syscall
%endmacro

section .data
    m1 db "Enter first String: "
    l1 equ $-m1

    m2 db "Enter second String: "
    l2 equ $-m2

    m3 db "strings are equal", 10
    l3 equ $-m3

    m4 db "strings are not equal", 10
    l4 equ $-m4

section .bss
    str1 resb 25
    str2 resb 25
    len1 resb 1
    len2 resb 1

section .text
global _start

_start:
    ; -------- Input first string --------
    rw 1,1,m1,l1              ; print "Enter first String"
    rw 0,0,str1,25            ; read first string into str1
    dec rax                   ; remove newline
    mov [len1], al            ; store length

    ; -------- Input second string --------
    rw 1,1,m2,l2              ; print "Enter second String"
    rw 0,0,str2,25            ; read second string into str2
    dec rax
    mov [len2], al

    ; -------- Compare lengths --------
    mov al, [len1]
    mov bl, [len2]
    cmp al, bl
    jne notequal              ; if lengths differ → not equal

    ; -------- Compare strings --------
    mov rsi, str1             ; point rsi to str1
    mov rdi, str2             ; point rdi to str2
    mov cl, [len1]            ; number of characters
    cld                       ; clear direction flag
    repe cmpsb                ; compare strings byte by byte
    cmp cl, 0
    jne notequal              ; if mismatch → not equal

    ; -------- If equal --------
    rw 1,1,m3,l3              ; print "strings are equal"
    jmp exit

notequal:
    rw 1,1,m4,l4              ; print "strings are not equal"

exit:
    rw 60,0,0,0               ; syscall exit


;---------------code - 2----------------------
%macro rw 4
    mov rax, %1
    mov rdi, %2
    mov rsi, %3
    mov rdx, %4
    syscall
%endmacro

section .data
msg1 db "enter string ", 0ah
msg1len equ $ - msg1

msg2 db "enter second string", 0ah
msg2len equ $ - msg2

same db "strings are equal", 0ah
samelen equ $ - same

not_same db "strings are not same", 0ah
not_same_len equ $ - not_same

section .bss
str1 resb 10
str2 resb 10
cnt1 resb 1
cnt2 resb 1

section .text
global _start

_start:
    ; prompt and read string1
    rw 1, 1, msg1, msg1len
    rw 0, 0, str1, 10
    mov [cnt1], al

    ;remove newline from string1
    movzx rcx, byte [cnt1]
    cmp rcx, 0
    je skip_remove1
    mov rbx, str1
    mov al, [rbx + rcx - 1]
    cmp al, 0x0a
    jne skip_remove1
    dec byte [cnt1]
    mov byte [rbx + rcx - 1], 0
skip_remove1:

    ; prompt and read string2
    rw 1, 1, msg2, msg2len
    rw 0, 0, str2, 10
    mov [cnt2], al

    ; remove newline from string2
    movzx rcx, byte [cnt2]
    cmp rcx, 0
    je skip_remove2
    mov rbx, str2
    mov al, [rbx + rcx - 1]
    cmp al, 0x0a
    jne skip_remove2
    dec byte [cnt2]
    mov byte [rbx + rcx - 1], 0
skip_remove2:

    ; compare lengths
    mov al, [cnt1]
    mov bl, [cnt2]
    cmp al, bl
    jne strings_not_equal

    mov rcx, rax
    mov rsi, str1
    mov rdi, str2
    cld
    repe cmpsb
    jne strings_not_equal

    rw 1, 1, same, samelen
    jmp done

strings_not_equal:
    rw 1, 1, not_same, not_same_len

done:
    mov rax, 60
    xor rdi, rdi
    syscall

