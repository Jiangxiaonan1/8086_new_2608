section code 
mov ax,0xb800
mov es,ax

mov byte [es:0x00], 'L'
mov byte [es:0x01], 0x70
mov byte [es:0x02], 'A'
mov byte [es:0x03], 0x70
mov byte [es:0x04], 'B'
mov byte [es:0x05], 0x70
mov byte [es:0x06], 'E'
mov byte [es:0x07], 0x70
mov byte [es:0x08], 'L'
mov byte [es:0x09], 0x70

;在屏幕上显示标号的汇编地址（段内偏移）
mov ax,number
mov bl,10
div bl
add ah,0x30
mov byte [es:0x0a],ah
mov byte [es:0x0b],0x70

mov ah,0
div bl
add ah,0x30
mov byte [es:0x0c],ah
mov byte [es:0x0d],0x70

mov ah,0
div bl
add ah,0x30
mov byte [es:0x0e],ah
mov byte [es:0x0f],0x70

mov ah,0
div bl
add ah,0x30
mov byte [es:0x10],ah
mov byte [es:0x11],0x70

jmp $

number db 0,0,0,0

  times 510-($-$$) db 0
                   db 0x55,0xaa