; rev a string read from input char by char from str to rev_str 
; then comapring char by char from beg of str & rev_str, to check whether it is palindrome or not

data segment 
prompt db 0ah, 0dh, "Enter a string : $"
prompto db 0ah, 0dh, "Reversed string is : $"
prompt_pal db 0ah, 0dh, "is a palindrome $"
prompt_npal db 0ah, 0dh, "is not a palindrome $"
str db 20, ?, 20 dup('$')
rev_str db 20 dup('$')
data ends 

code segment 
assume ds:data, cs:code

printf MACRO msg
    lea dx, msg
    mov ah, 09h
    int 21h
ENDM

start :
    mov ax, data
    mov ds, ax
    
    printf prompt
    lea dx, str
    mov ah, 0ah
    int 21h

    printf prompto 

    ; si (poiting at last char of str) = OFFSET str + 2 (maxlen & actlen) + [str+1] (act len of str excl 0Dh & $) - 1 (indexed from 0 ie initially pointed at first)
    ; di (pointing at beg of rev_str)
    mov cl, [str + 1] ; actual length of string at index 1, [str + 1] or [str[1]]
    mov ch, 0
    mov si, OFFSET str 
    add si, cx
    inc si 
    mov di, OFFSET rev_str

; reading str from reverse and storing it in rev_str 
lp:
    mov dl, [si]
    mov [di], dl
    inc di
    dec si
    loop lp

    printf rev_str

    mov cl, [str + 1]
    mov ch, 0
    mov si, OFFSET str 
    add si, 2
    mov di, OFFSET rev_str

; comparing char by char from str and rev_str for palindrome
llp:
    mov dl, [si]
    cmp dl, [di]
    jne npal
    loop llp
    printf prompt_pal
    jmp exit_final

npal:
    printf prompt_npal

exit_final:
    mov ah, 4Ch
    int 21h

code ends 
end start