; To assemble and link:
; nasm -f obj my_program.asm -o my_program.obj
; alink -oPE my_program.exe my_program.obj

section .data
    msg db 'Hello, World!', 0dh, 0ah, '$'
    
section .stack
    resb 256  ; Reserve 256 bytes for the stack

section .text
    global _start
    
_start:
    ; Initialize the DS register
    mov ax, section.data
    mov ds, ax
    
    ; Display the message
    mov ah, 09h      ; MS-DOS display string function
    mov dx, msg      ; address of the string
    int 21h          ; call MS-DOS interrupt
    
    ; Exit the program
    mov ax, 4c00h    ; MS-DOS exit function
    int 21h          ; call MS-DOS interrupt
