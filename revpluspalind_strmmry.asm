; check string palindrome in mmry  = find rev + compare byte by byte (char)
data segment 
STR db "malayalam$"
STR_BEG EQU OFFSET STR
STR_LEN EQU 9
STR_END EQU (STR_BEG + STR_LEN - 1)
STR_REV db 20 dup('$')
str_npal db 0ah, 0dh, "is not a palindrome$"
str_pal db 0ah, 0dh, "is a palindrome$"
data ends

code segment 
assume ds:data, cs:code 

start :
    mov ax, data
    mov ds, ax

    mov cx, STR_LEN
    mov si, STR_END
    mov di, OFFSET STR_REV

; rev the str char by char into str_rev
lp:
    mov dl, [si]
    mov [di], dl
    inc di
    dec si
    loop lp

    mov cx, STR_LEN
    mov si, STR_BEG
    mov di, OFFSET STR_REV

; cmp str & rev_str char by char to check whether it is palindrome
llp:
    mov dl, [si]
    cmp dl, [di]
    jne npal
    inc di
    inc si
    loop llp

    mov dx, OFFSET str_pal
    mov ah, 09h
    int 21h
    jmp exit_final

npal: 
    mov dx, OFFSET str_npal
    mov ah, 09h
    int 21h

exit_final:
    mov ah, 4Ch
    int 21h

code ends 
end start