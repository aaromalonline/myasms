data segment
    ; --- DOS INPUT BUFFER ---
    MAX_LEN     DB 5           ; Max 3 chars (e.g., 99 + CR + safety)
    ACTUAL_LEN  DB ?           
    INPUT_STR   DB 5 DUP('$')  
    
    ; --- Messages ---
    msg_prompt  DB 0dh, 0ah, "Enter Temp in Celsius (0-99): $"
    msg_result  DB 0dh, 0ah, "Fahrenheit: $"
data ends

code segment
    assume cs:code, ds:data
    
; Macro to display a string (DX must be pre-loaded with address)
print_str macro msg
    lea dx, msg
    mov ah, 09h
    int 21h
endm

; -------------------------------------------------------------------------
; Procedure to display the number stored in AX (Binary to ASCII Conversion)
; -------------------------------------------------------------------------
display_ax_dec proc
    push bx
    push cx
    push dx
    push si
    
    mov cx, 0           ; CX = Digit Counter
    mov bx, 10          ; BX = Divisor (10)
    
conversion_loop:
    mov dx, 0           ; Clear DX for 16-bit division (AX / BX)
    div bx              ; AX = Quotient, DX = Remainder (the digit)
    
    push dx             ; Push the remainder (digit) onto the stack
    inc cx              
    
    cmp ax, 0           ; Check if quotient (AX) is zero
    jne conversion_loop
    
display_loop:
    pop dx              ; Retrieve the digit from the stack
    add dl, 30h         ; Convert to ASCII ('0'-'9')
    
    mov ah, 02h         ; DOS Function: Display Character
    int 21h             
    
    loop display_loop
    
    pop si
    pop dx
    pop cx
    pop bx
    ret
display_ax_dec endp
    
start:
    mov ax, data
    mov ds, ax

    ; --- 1. Read Input String (Function 0Ah) ---
    print_str msg_prompt
    lea dx, MAX_LEN
    mov ah, 0Ah
    int 21h
    
    ; Get actual length and pointer
    mov cl, ACTUAL_LEN      ; CL = N (Total user chars)
    mov ch, 0               ; CX = N
    lea si, INPUT_STR       ; SI points to start of data

    ; --- 2. Convert ASCII String to Binary Number (C) ---
    ; Result will be stored in AX (Celsius temperature)
    mov ax, 0               ; AX = Final Binary Value (Result)
    mov bx, 10              ; BX = Multiplier (10)
    
ascii_to_bin_loop:
    cmp cx, 0               ; Check if done
    je start_calculation
    
    mov al, [si]            ; AL = Current ASCII character
    sub al, 30h             ; AL = Numerical digit (0-9)
    
    ; Multi-digit conversion: AX = AX * 10 + AL
    
    push cx                 ; Save loop counter CX
    push dx                 ; Save DX
    
    mov cl, 10              ; Move 10 into CL for multiplication
    mul bx                  ; AX = AX * BX (AX * 10). DX is 0, so DX:AX remains AX.
    
    pop dx
    pop cx
    
    add al, [si]            ; Add the new digit (AL) to the total in AL (from previous mul)
    
    inc si                  ; Move to next character
    loop ascii_to_bin_loop
    
start_calculation:
    ; AX now holds the Celsius temperature (C)
    
    ; --- 3. Calculation: F = (C * 9 / 5) + 32 ---
    
    ; Step 1: C * 9
    mov bl, 9               ; BL = 9
    mov bh, 0               ; BX = 9
    mul bx                  ; AX = AX * 9 (Result may require DX, assume it fits in AX for common values)
                            ; DX:AX holds C * 9
                            
    ; Step 2: (C * 9) / 5
    mov bl, 5               ; BL = 5
    mov bh, 0               ; BX = 5 (Divisor)
    div bx                  ; AX = (C * 9) / 5 (Quotient in AX, Remainder ignored)
    
    ; Step 3: Result + 32
    add ax, 32              ; AX = F (Final Fahrenheit temperature)
    
    ; --- 4. Display Result ---
    
    print_str msg_result    ; Display "Fahrenheit: "
    call display_ax_dec     ; Display the integer result in AX

    ; --- 5. Terminate Program ---
    mov ax, 4C00h
    int 21h
code ends
end start