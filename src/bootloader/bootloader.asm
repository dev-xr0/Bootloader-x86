[ bits 16 ]
[ org 0x7C00 ]

; Chargement du fichier start_protect_mode.asm et kernel.c en mémoire 
mov ax, 0x0000
mov es, ax
mov bx, 0x0500
mov ah, 0x02
mov al, 16
mov ch, 0
mov cl, 2
mov dh, 0

int 0x13

jmp 0x0000:0x0500

; Signature du bootloader:

times 510 - ($ - $$) db 0
dw 0xAA55