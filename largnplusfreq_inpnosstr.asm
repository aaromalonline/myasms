; finding the largest & frequent no from inp nos (chars)

data segment
prompt db 0ah, 0dh, "Enter < 10 nos : "
nos db 10, ?, 10 dup(?)
op db 3 dup("$")
prompt_o1 db 0ah, 0dh, "Largest no is : $"
prompt_o2 db 0ah, 0dh, "Frequent no is : $"
data ends 

code segment
assume ds:data, cs:code  

printf MACRO msg
    lea dx, msg
    mov ah, 09h
    int 21h
ENDM

start:
    mov ax, data
    mov ds, ax

    printf prompt
    lea dx, nos
    mov ah, 0ah
    int 21h
    mov cl, [nos + 1]
    mov ch, 0
    dec cx

    mov si, OFFSET nos
    add si, 2
    mov al, [si]
    xor al, 30h
    inc si

;finding the larg by comparing each char in nos with al
lp:
    mov bl, [si]
    xor bl, 30h
    cmp bl, al
    ja change_larg

continue:
    inc si
    loop lp
    xor al, 30h
    mov op, al
    jmp exit_final

change_larg:
    mov al, bl
    jmp continue

exit_final: 
    printf prompt_o1
    printf op
    mov ah, 4Ch
    int 21h 

code ends
end start