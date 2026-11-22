app_lba_start equ 100
section mbr align=16 vstart=0x7c00
;栈
mov ax,0
mov sp,ax
mov ss,ax
;dx:ax 存储用户程序加载的物理地址,转换为段地址
mov ax,[cs:phy_base]
mov dx,[cs:phy_base+2]
mov bx,16
div bx
mov ds,ax
mov es,ax

xor di,di
xor bx,bx
mov si,app_lba_start
call read_hard_disk_0
;dx:ax判断用户程序占几个扇区，每个扇区512字节
mov dx,[2]
mov ax,[0]
mov bx,512
div bx
cmp ax,0
jz .recalculate_segment_address
cmp dx,0
jnz .continue_read_hard_disk_0

sub ax,1

.continue_read_hard_disk_0:
push ds
mov cx,ax
;新的扇区会加载到新的段地址（每个段512字节）
.read_remaining_hard_disk_0:
mov ax,ds
add ax,0x20
mov ds,ax
xor di,di
xor bx,bx
add si,1
call read_hard_disk_0
loop .read_remaining_hard_disk_0
pop ds

.recalculate_segment_address:
;用户程序段地址重定位
mov dx,[8]
mov ax,[6]
call .do_recalculate_segment_address
mov [6],ax
mov bx,0x0c
mov cx,[0x0a]
.loop_do_recalculate_segment_address:
mov dx,[bx+2]
mov ax,[bx]
call .do_recalculate_segment_address
mov [bx],ax
add bx,4
loop .loop_do_recalculate_segment_address
;进入用户程序
jmp far [4]
;--------------------------------------------------------------------------------------------------------------
.do_recalculate_segment_address:
; 入参 dx:ax，返参ax
push dx
add ax,[cs:phy_base]
adc dx,[cs:phy_base+2]
shr ax,4
ror dx,4
and dx,0xf000
or ax,dx
pop dx
ret

;--------------------------------------------------------------------------------------------------------------
read_hard_disk_0:                        ;从硬盘读取一个逻辑扇区
                                         ;输入：DI:SI=起始逻辑扇区号
                                         ;      DS:BX=目标缓冲区地址
         push ax
         push bx
         push cx
         push dx
      
         mov dx,0x1f2
         mov al,1
         out dx,al                       ;读取的扇区数

         inc dx                          ;0x1f3
         mov ax,si
         out dx,al                       ;LBA地址7~0

         inc dx                          ;0x1f4
         mov al,ah
         out dx,al                       ;LBA地址15~8

         inc dx                          ;0x1f5
         mov ax,di
         out dx,al                       ;LBA地址23~16

         inc dx                          ;0x1f6
         mov al,0xe0                     ;LBA28模式，主盘
         or al,ah                        ;LBA地址27~24
         out dx,al

         inc dx                          ;0x1f7
         mov al,0x20                     ;读命令
         out dx,al

  .waits:
         in al,dx
         and al,0x88
         cmp al,0x08
         jnz .waits                      ;不忙，且硬盘已准备好数据传输 

         mov cx,256                      ;总共要读取的字数
         mov dx,0x1f0
  .readw:
         in ax,dx
         mov [bx],ax
         add bx,2
         loop .readw

         pop dx
         pop cx
         pop bx
         pop ax
      
         ret

phy_base dd 0x10000 ;用户程序加载的物理地址 

times 510-($-$$)db 0
db 0x55,0xaa