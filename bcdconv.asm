data segment
    msg_prompt  db 0dh, 0ah, "Enter 8 bits (e.g., 01100011): $"
    msg_valid   db 0dh, 0ah, "Valid BCD. XS3 is: $"
    msg_invalid db 0dh, 0ah, "Invalid BCD. Gray is: $"
data ends

code segment
    assume cs:code, ds:data
    
start:
    ; --- 1. Setup Data Segment ---
    mov ax, data
    mov ds, ax

    ; --- 2. Read 8-bit Input ---
    lea dx, msg_prompt
    mov ah, 09h
    int 21h
    
    xor bx, bx          ; BL will hold the 8-bit input
    mov cx, 08h         ; Loop 8 times
read_loop:
    mov ah, 01h         ; DOS Function: Read Character (reads into AL)
    int 21h             
    
    and al, 0fh         ; Convert ASCII '0' or '1' to numerical 0 or 1
    shl bl, 1           ; Shift current BL left (make room for new bit)
    or bl, al           ; OR the new bit into BL
loop read_loop          ; Loop until 8 bits are read
    
    ; --- 3. BCD Validity Check ---
    mov ah, bl          ; Copy input to AH for upper nibble check
    mov cl, 04h
    shr ah, cl          ; AH = Upper Nibble
    and ah, 0fh         ; Ensure AH is just the nibble value (0-15)

    cmp ah, 09h         ; Check Upper Nibble: 1010b (10) or greater is invalid
    ja invalid_bcd_path 

    mov al, bl          ; Copy input to AL for lower nibble check
    and al, 0fh         ; AL = Lower Nibble
    cmp al, 09h         ; Check Lower Nibble
    ja invalid_bcd_path 

    ; --- 4. VALID BCD PATH: Calculate Excess-3 (XS3) ---
    jmp valid_bcd_path

; -----------------------------------------------------------
; VALID BCD PATH: Calculate XS3 (Add 0011h to each nibble)
; -----------------------------------------------------------
valid_bcd_path:
    print_str msg_valid
    mov cl, 04h

    ; Calculate XS3 Upper Nibble in AH
    mov ah, bl          ; Copy input to AH
    shr ah, cl          ; AH = Upper Nibble
    add ah, 03h         ; Add 3 for XS3

    ; Calculate XS3 Lower Nibble in AL
    mov al, bl          ; Copy input to AL
    and al, 0fh         ; AL = Lower Nibble
    add al, 03h         ; Add 3 for XS3

    ; Assemble the final 8-bit result in BL
    shl ah, cl          
    xor bl, bl          ; Clear BL
    or bl, ah           ; Set upper nibble
    or bl, al           ; Set lower nibble 
    
    jmp display_result
    
; -----------------------------------------------------------
; INVALID BCD PATH: Calculate Gray Code
; -----------------------------------------------------------
invalid_bcd_path:
    print_str msg_invalid

    ; Calculate Gray Code G = B XOR (B >> 1)
    mov al, bl          ; AL = Input B
    mov ah, bl          ; AH = B >> 1
    shr ah, 1           
    xor al, ah          ; AL = G
    mov bl, al          ; BL holds the Gray Code result

    ; Jumps implicitly to display_result
    
; -----------------------------------------------------------
; Display Result (Final BCD, XS3, or Gray Code is in BL)
; -----------------------------------------------------------
display_result:
    call display_hex_byte ; Display BL as two hex digits

    mov ax, 4C00h       ; Terminate program
    int 21h

; =========================================================================
; MACROS AND PROCEDURES
; =========================================================================

; MACRO to display a string (DX must be pre-loaded with address)
print_str macro var
    lea dx, var
    mov ah, 09h
    int 21h
endm

; Procedure to display a single byte (in AL or BL) as two ASCII hex characters
display_hex_byte proc
    push ax             
    push cx
    push dx             ; Preserve all necessary registers
    push bx
    
    mov ch, bl          ; CH = copy of the byte (for upper nibble)
    mov cl, 04h
    shr ch, cl          ; CH now holds the upper nibble
    
    ; Convert Upper Nibble (CH) to ASCII Hex
    cmp ch, 09h         
    jbe is_digit_upper
    add ch, 07h         ; Add 7 for A-F 
is_digit_upper:
    add ch, 30h         ; Convert to ASCII digit (0-9)
    mov dl, ch          ; Load DL with the first hex char
    mov ah, 02h         ; DOS Function: Display Character
    int 21h
    
    ; Convert Lower Nibble (BL masked) to ASCII Hex
    mov ch, bl          ; CH = original byte (for lower nibble)
    and ch, 0fh         ; Mask off upper nibble
    
    cmp ch, 09h
    jbe is_digit_lower
    add ch, 07h         ; Add 7 for A-F
is_digit_lower:
    add ch, 30h         ; Convert to ASCII digit
    mov dl, ch          ; Load DL with the second hex char
    mov ah, 02h
    int 21h
    
    pop bx              ; Restore registers
    pop dx
    pop cx              
    pop ax
    ret                 
display_hex_byte endp

code ends
end start
