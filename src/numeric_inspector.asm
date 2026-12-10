%include "io64.inc"
section .bss
     sum resq 1
     subs resq 1
     rem resq 1
     divi resq 1
     mult resq 1
     stored_byte resq 1
     stored_word resq 1
     stored_dword resq 1
     stored_qword  resq 1
     stored_first resq 1
     stored_second resq 1
     signed_sum resq 1
section .data
    byte_value db 0x2A 
    word_value dw 0x1234 
    dword_value dd 0x12345678 
    qword_value dq 0x1122334455667788 
    first_number dq 125 
    second_number dq 8
    signed_number dq -37 
    MULTIPLIER equ 3
section .text
global main
main:
    mov rbp, rsp                   ; i put this first because sasm needs it for the debugger to work correctly

    ; --- Part B, Task 1: load values from memory into registers ---
    movzx rsi, byte[byte_value]    ; i used zero extension because the value is smaller than the register which autofills extra bits to zero
    movzx rbx, word[word_value]    ; the same logic as the byte_value
    mov ecx, dword[dword_value]    ; i used ecx because it is the lower 32 bits of rcx, so the size matches and writing to it clears the upper 32 bits (movzx has no dword form)
    mov r9, qword[qword_value]     ; the value size and register already match so i didn't have the need to use lower bit registers
    mov rax, qword[first_number]   ; i loaded 125 into rax because i use rax for all the arithmetic
    mov r8, qword[second_number]   ; i keep 8 in r8 the whole time so i can reuse it in every operation

    ; --- Part B, Task 2: store register values back into memory ---
    mov [stored_byte], rsi         ; i stored each register into its own memory box so i can check it matches the original (0x2A)
    mov [stored_word], rbx         ; 0x1234
    mov [stored_dword], rcx        ; 0x12345678
    mov [stored_qword], r9         ; 0x1122334455667788
    mov [stored_first], rax        ; 125, i stored it before the math because add overwrites rax
    mov [stored_second], r8        ; 8

    ; --- Part C: arithmetic ---
    add rax, r8                    ; rax becomes 125 + 8 = 133, the result replaces the old value in rax
    mov [sum], rax                 ; i saved the sum to memory before using rax again

    mov rax, qword[first_number]   ; i had to load 125 again because add changed rax to 133
    sub rax, r8                    ; rax becomes 125 - 8 = 117
    mov [subs], rax                ; saved the difference

    mov rax, qword[first_number]   ; loaded 125 again for the same reason
    imul rax, r8                   ; rax becomes 125 * 8 = 1000, i couldn't use memory as the destination because imul needs a register there
    mov [mult], rax                ; saved the product

    mov rax, qword[first_number]   ; loaded 125 again as the number to divide
    xor rdx, rdx                   ; div divides rdx and rax together as one number, so if rdx holds junk the result is wrong or the program crashes, so i set it to zero first
    div r8                         ; div divides rdx:rax by the register i type after it, then puts the quotient in rax and the remainder in rdx
    mov [divi], rax                ; saved the quotient (15)
    mov [rem], rdx                 ; saved the remainder (5), it is in rdx not rax

    ; --- Signed arithmetic ---
    mov r10, [signed_number]
    add r10, r8                    ; r10 becomes -37 + 8 = -29, add works the same for negative numbers because of two's complement
    mov [signed_sum], r10
    
    xor rax, rax                   ; since the program needs to exit with the code 0 and it uses rax as its exit, i used xor rax, rax so that rax will have 0 stored in it
    ret
