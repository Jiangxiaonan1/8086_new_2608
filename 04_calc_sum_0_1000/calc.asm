mov ax,0
mov cx,1000
mov bx,0
mov dx,0
.calc:
add al,1
adc ah,0
add bl,al
adc bh,ah 
adc dx,0
loop .calc

mov sp,0
mov cx,0
mov ss,cx

mov cx,0x0a
mov si,0

mov ax,dx

.divide:
mov cl,10
div cl
cmp al,0
jz .next
mov ah,0
jmp .divide

.next mov dl,ah
xor dh,dh
mov ax,bx

.divide2:
mov cx,10
div cx
cmp ax,0
mov [0x7c00+.store+si],dl
jz .dislplay
inc si
xor dx,dx
jmp .divide2

.dislplay:
mov ax,0xb800
mov es,ax
mov bx,0
.display:
pop ax
add al,0x30
mov word[es:bx],ax
inc bx
mov byte[es:bx],0x70
inc bx
cmp sp,0
jnz .display

jmp $
.srore times 10 db 0
times 510-($-$$)db 0
db 0x55,0xaa