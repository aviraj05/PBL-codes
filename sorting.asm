;-------------------SORTING (W/O input)------------------------------------
%macro rw 4
   mov rax, %1
   mov rdi, %2
   mov rsi, %3
   mov rdx, %4
   syscall
%endmacro

section .data
Arr db 05H, 01H, 0AH, 25H, 45H
S1 db "Sorting array is",0ah
S2 equ $-S1

section .bss

result resb 15

section .text
global _start
_start :

mov BL, 4
NextP : mov CL, 4
        mov rsi, Arr
NextC : mov AL, [rsi]
        CMP AL, [rsi + 1]
        jbe NoEX
        XCHG AL, [rsi + 1]
        MOV [rsi], AL
NoEX :
        INC rsi
        DEC CL
JNZ NextC
DEC BL
JNZ NextP

rw 1,1,S1,S2
 mov DL, 5
 mov rdi, Arr
 mov rsi, result
 NextEL: mov CL, 02
          mov AL, [rdi]
 NextD : ROL AL, 4
         MOV BL, AL
         AND AL, 0FH
         CMP AL, 09H
 JBE down
       Add AL, 07H
 down :Add AL, 30H
  mov [rsi], AL
  INC rsi
  mov AL,BL
  DEC CL
  JNZ NextD
  ;INC rsi
  mov byte [rsi], 0AH
  INC rsi
  INC rdi
  DEC DL
  JNZ NextEL    
  rw 1,1,result,15
  rw 60,0,0,0


;--------------------------------(SORTING W Input)---------------------------------------------------
section .data
    prompt db "Enter 5 hex numbers (e.g., 05 01 0A 25 45): "
    promptlen equ $-prompt

    msg db "Sorting array is", 0Ah
    msglen equ $-msg

section .bss
    input resb 32         ; buffer for user input
    Arr resb 5            ; array to store parsed bytes
    result resb 15        ; buffer to store formatted output

%macro rw 4               ; syscall macro
    mov rax, %1
    mov rdi, %2
    mov rsi, %3
    mov rdx, %4
    syscall
%endmacro

section .text
global _start
_start:

    ; === STEP 1: Prompt user ===
    rw 1, 1, prompt, promptlen

    ; === STEP 2: Read input string ===
    rw 0, 0, input, 32

    ; === STEP 3: Parse hex input into array ===
    mov rsi, input        ; rsi → input buffer
    mov rdi, Arr          ; rdi → array
    mov rcx, 5            ; loop for 5 numbers

parse_loop:
    xor rbx, rbx          ; clear accumulator
    mov rdx, 2            ; expect 2 hex digits per number

parse_digit:
    mov al, [rsi]
    cmp al, ' '
    je store_byte
    cmp al, 10
    je store_byte
    cmp al, 0
    je store_byte

    ; Convert ASCII hex to binary
    cmp al, '0'
    jl store_byte
    cmp al, '9'
    jle dec_digit
    cmp al, 'A'
    jle upper_hex
    cmp al, 'a'
    jle lower_hex
    jmp store_byte

dec_digit:
    sub al, '0'
    jmp shift_and_add

upper_hex:
    sub al, 'A'
    add al, 10
    jmp shift_and_add

lower_hex:
    sub al, 'a'
    add al, 10

shift_and_add:
    shl rbx, 4
    add bl, al
    inc rsi
    dec rdx
    jnz parse_digit

store_byte:
    mov [rdi], bl
    inc rdi
    inc rsi
    loop parse_loop

    ; === STEP 4: Sort the array using bubble sort ===
    mov bl, 4             ; outer loop counter
NextP:
    mov cl, 4             ; inner loop counter
    mov rsi, Arr
NextC:
    mov al, [rsi]
    cmp al, [rsi + 1]
    jbe NoEX
    xchg al, [rsi + 1]
    mov [rsi], al
NoEX:
    inc rsi
    dec cl
    jnz NextC
    dec bl
    jnz NextP

    ; === STEP 5: Print message ===
    rw 1, 1, msg, msglen

    ; === STEP 6: Convert sorted array to hex string ===
    mov dl, 5             ; number of elements
    mov rdi, Arr          ; source array
    mov rsi, result       ; destination buffer

NextEL:
    mov cl, 2             ; two hex digits per byte
    mov al, [rdi]
NextD:
    rol al, 4             ; bring next nibble to low bits
    mov bl, al
    and al, 0Fh
    cmp al, 9
    jbe digit
    add al, 7
digit:
    add al, 30h
    mov [rsi], al
    inc rsi
    mov al, bl
    dec cl
    jnz NextD

    mov byte [rsi], 0Ah   ; newline
    inc rsi
    inc rdi
    dec dl
    jnz NextEL

    ; === STEP 7: Print result ===
    rw 1, 1, result, 15

    ; === STEP 8: Exit ===
    rw 60, 0, 0, 0