;********* Addition of array (W/O input)  ****************
section .data
    array db 11h,12h,13h,14h,15h

    msg db "result: "
    msglen equ $-msg

section .bss
    result resw 1
    hexStr resb 4

%macro rw 4
    mov rax,%1
    mov rdi,%2
    mov rsi,%3
    mov rdx,%4
    syscall
%endmacro

section .text
global _start
_start:
    mov rsi,array
    mov ax,0h
    mov bx,0h
    mov cx,5

up2:
    mov bl,byte[rsi]
    add ax,bx
    jnc skip
    inc ah

skip:
    inc rsi
    dec cx
    jnz up2

    mov word[result],ax

    rw 1,1,msg,msglen

   mov ax,[result]
   mov rcx,4
   mov rdi,hexStr

hex_loop:
    rol ax,4             ; bring next nibble into low 4 bits
    mov bl,al
    and bl,0Fh           ; isolate that nibble
    cmp bl,9
    jbe digit
    add bl,7
digit:
    add bl,'0'
    mov [rdi],bl
    inc rdi
    loop hex_loop

rw 1,1,hexStr,4

rw 60,0,0,0


;**********Addition(W input)****************************
section .data
    prompt db "Enter 5 decimal numbers separated by space: ",0ah
    promptlen equ $-prompt

    msg db "result: "
    msglen equ $-msg

section .bss
    input resb 32        
    array resb 5         
    result resw 1        
    hexStr resb 4        

%macro rw 4             
    mov rax, %1          
    mov rdi, %2           
    mov rsi, %3           
    mov rdx, %4           
    syscall
%endmacro

section .text
global _start
_start:

    ; === STEP 1: Prompt user for input ===
    rw 1, 1, prompt, promptlen     ; write(prompt)

    ; === STEP 2: Read input string ===
    rw 0, 0, input, 32             ; read(input)

    ; === STEP 3: Parse input string into 5 decimal numbers ===
    mov rsi, input                 
    mov rdi, array                 
    mov rcx, 5                     
parse_loop:
    xor rbx, rbx                   ; clear number accumulator

parse_digit:
    mov al, [rsi]                  ; read next char
    cmp al, ' '                    ; space = delimiter
    je store_byte
    cmp al, 10                     ; newline = delimiter
    je store_byte
    cmp al, 0                      ; null terminator
    je store_byte
    sub al, '0'                    ; convert ASCII to digit
    cmp al, 9
    ja store_byte                  ; if not digit, treat as delimiter
    imul rbx, rbx, 10              ; multiply accumulator by 10
    add rbx, rax                   ; add digit
    inc rsi
    jmp parse_digit

store_byte:
    mov [rdi], bl                  
    inc rdi                       
    inc rsi                        
    loop parse_loop               

    ; === STEP 4: Sum array values with overflow detection ===
    mov rsi, array                 
    xor ax, ax                    
    xor bx, bx                  
    mov cx, 5                      

up2:
    mov bl, byte [rsi]             
    add ax, bx                     
    jnc skip                       
    inc ah                        

skip:
    inc rsi
    dec cx
    jnz up2

    mov word [result], ax          

    ; === STEP 5: Print "result: " ===
    rw 1, 1, msg, msglen

    ; === STEP 6: Convert result to hex string ===
    mov ax, [result]               ; load result
    mov rcx, 4                     ; 4 hex digits
    mov rdi, hexStr                ; rdi → hexStr buffer

hex_loop:
    rol ax, 4                      ; rotate left 4 bits
    mov bl, al
    and bl, 0Fh                    ; isolate low nibble
    cmp bl, 9
    jbe digit
    add bl, 7                      ; convert A-F

digit:
    add bl, '0'                    ; convert to ASCII
    mov [rdi], bl
    inc rdi
    loop hex_loop

    rw 1, 1, hexStr, 4

    rw 60, 0, 0, 0