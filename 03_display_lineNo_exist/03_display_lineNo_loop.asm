mov ax,0xb800
mov es,ax

mov byte[es:0x00],'L'
mov byte[es:0x01],0x70
mov byte[es:0x02],':'
mov byte[es:0x03],0x70

mov si,0x7c00+number
mov ax,number
mov bl,10

.storage_loop:
div bl
mov [si], ah
add si,0x01
mov ah,0
;商不为零，继续循环
cmp al,0
jnz .storage_loop

mov si,0x0003
mov bx,0x0004
mov cx,0x0004
.display_loop:
mov al,[0x7c00+number+si]
add al,0x30
mov [es:bx],al
add bx,1
mov byte[es:bx],0x70
add bx,1
dec si
loop .display_loop




 jmp $
 number db 0,0,0,0
times 510-($-$$) db 0
db 0x55,0xaa