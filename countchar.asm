data segment
    ; The input string. The first character 'H' will be counted.
    MY_STRING DB 'Hello World! How are you?', '$'
    
    ; Variable to store the final count.
    CHAR_COUNT DB 0
    
    ; Output messages
    msg_prompt DB 0dh, 0ah, "The first character is: $"
    msg_count  DB "Count: $"
    msg_end    DB 0dh, 0ah, "$"
data ends

code segment
    assume cs:code, ds:data
    
start:
    ; --- 1. Setup Data Segment ---
    mov ax, data
    mov ds, ax
    
    ; --- 2. Initialization ---
    
    ; SI points to the start of the string
    lea si, MY_STRING
    
    ; AL stores the character to search for (the first character)
    mov al, [si]        ; AL = MY_STRING[0] ('H')
    
    ; BX will hold the final count (Initialized to 0)
    xor bx, bx          
    
    ; --- 3. Display the Character Being Counted ---
    
    ; Display prompt
    lea dx, msg_prompt
    mov ah, 09h
    int 21h
    
    ; Display the character itself (in AL)
    mov dl, al
    mov ah, 02h
    int 21h

    ; Display the 'Count:' message
    lea dx, msg_count
    mov ah, 09h
    int 21h

    ; --- 4. Search and Count Loop ---
    
search_loop:
    inc si              ; Move pointer to the next character
    
    ; CX is NOT used for loop counting; we use the '$' sentinel.
    
    ; Check for string terminator '$'
    cmp byte ptr [si], '$'
    je end_search       ; If [SI] is '$', jump out of the loop
    
    ; Compare current character with the target character (in AL)
    cmp al, [si]
    
    ; If characters are equal, increment the count (BX)
    je increment_count
    
    jmp search_loop     ; Continue the loop
    
increment_count:
    inc bl              ; Increment the low byte of the counter BX
    jmp search_loop     ; Continue the loop
    
end_search:
    ; --- 5. Display Final Count ---
    
    ; The count is in BL. Convert it to ASCII for display.
    ; NOTE: This simple conversion only works for counts 0-9.
    add bl, 30h         ; Convert binary count (e.g., 5) to ASCII ('5')
    
    ; Store final count in the data segment
    mov CHAR_COUNT, bl  
    
    ; Display the ASCII count
    mov dl, bl
    mov ah, 02h
    int 21h

    ; Display newline/end message
    lea dx, msg_end
    mov ah, 09h
    int 21h
    
    ; --- 6. Terminate Program ---
    mov ax, 4C00h
    int 21h
code ends
end start
