data segment
    ; Test string (MUST be terminated by '$')
    ; Example 1: 'MADAM' (Palindrome)
    ; Example 2: 'LEVEL' (Palindrome)
    ; Example 3: 'RACECAR' (Palindrome)
    ; Example 4: 'HELLO' (Not Palindrome)
    MY_STRING DB 'MADAM$' 

    msg_yes   DB 0dh, 0ah, "The string IS a Palindrome.$"
    msg_no    DB 0dh, 0ah, "The string IS NOT a Palindrome.$"
data ends

code segment
    assume cs:code, ds:data
    
start:
    ; --- 1. Setup Data Segment ---
    mov ax, data
    mov ds, ax
    
    ; --- 2. Setup Pointers ---
    
    ; Initialize SI (Source Index) to point to the start of the string
    lea si, MY_STRING
    
    ; Initialize DI (Destination Index) to point to the end of the string
    lea di, MY_STRING  ; DI starts at the beginning
    
    ; Find the end of the string (where '$' is located)
    find_end:
        cmp byte ptr [di], '$'  ; Check if the current byte is the terminator
        je end_found            ; If yes, DI points to '$'
        inc di                  ; If not, move to the next byte
        jmp find_end
        
    end_found:
        dec di                  ; Move DI back one position, so it points to the LAST character ('M')
        
    ; --- 3. Comparison Loop ---
    ; SI points to the first char, DI points to the last char.
palindrome_check:
    
    ; If SI has passed or met DI, the string is a palindrome.
    cmp si, di
    jge is_palindrome           ; Jump if SI >= DI (all checks passed)
    
    ; Compare character at SI with character at DI
    mov al, [si]
    cmp al, [di]
    
    jne not_palindrome          ; If characters are NOT equal, it's NOT a palindrome.
    
    ; If characters match, move pointers inward
    inc si                      ; Move SI forward (to the right)
    dec di                      ; Move DI backward (to the left)
    
    jmp palindrome_check        ; Continue the loop
    
; --- 4. Display Results ---

not_palindrome:
    lea dx, msg_no
    jmp display
    
is_palindrome:
    lea dx, msg_yes

display:
    mov ah, 09h
    int 21h
    
    ; --- 5. Terminate Program ---
    mov ax, 4C00h
    int 21h
code ends
end start
