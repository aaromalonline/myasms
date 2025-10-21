data segment 
msg db 1,2,3,4,5
data ends

code segment 
assume cs:code, ds:data
start:
    mov ax, data
    mov ds, ax

    mov si, offset msg
    mov al, [si]
    mov cx, 4

loop_start: 
    inc si
    cmp al, [si]
    jb new_larg

continue: ; common loop updation & exit cond
    loop loop_start
    jmp code_ends

new_larg:
    mov al, [si]
    jmp continue

code_ends:
    mov ah, 4Ch
    int 21h

code ends
end start
