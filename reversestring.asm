data segment
    MY_STRING DB 'ASSEMBLY CODE', 0dh, 0ah, '$'
    
    ; Calculate the length of the string, excluding the '$' terminator.
    ; LENGTH = (Address of '$') - (Address of first character)
    STRING_START EQU OFFSET MY_STRING
    STRING_END EQU OFFSET $ - 1  ; '$' is the last character, so LENGTH = END - START
    
    ; We need the actual length for counting (13 chars + 2 control chars = 15 total bytes, excluding $)
    STRING_LENGTH EQU (STRING_END - STRING_START)
    
    msg_out DB 0dh, 0ah, "Original: ", 'ASSEMBLY CODE', 0dh, 0ah, '$'
    msg_rev DB 0dh, 0ah, "Reversed: $"
data ends

code segment
    assume cs:code, ds:data
    
start:
    ; --- 1. Setup Data Segment ---
    mov ax, data
    mov ds, ax

    ; --- 2. Display Original String ---
    lea dx, msg_out
    mov ah, 09h
    int 21h
    
    ; --- 3. Setup Pointers for Reversal ---
    lea si, MY_STRING         ; SI points to the start of the string
    
    ; Calculate the address of the last character we want to print.
    ; Length is 15 (excluding '$'). The last visible char is at index 14.
    mov cx, STRING_LENGTH     ; CX = 15 (The number of characters to print)
    lea si, MY_STRING[CX-1]   ; SI now points to the last character before '$' ('E' in 'CODE')

    ; --- 4. Display Prompt ---
    lea dx, msg_rev
    mov ah, 09h
    int 21h

    ; --- 5. Reverse Display Loop ---
    
reverse_loop:
    mov dl, [si]        ; Load the character pointed to by SI into DL
    
    ; Display the character
    mov ah, 02h
    int 21h
    
    dec si              ; Move SI one byte backward
    
    loop reverse_loop   ; Decrement CX, loop until CX = 0 (15 characters printed)

    ; --- 6. Terminate Program ---
    mov ax, 4C00h
    int 21h
code ends
end start
