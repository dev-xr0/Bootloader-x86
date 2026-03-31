[ bits 16 ]
[ org 0x7C00 ]

; Chargement du fichier start_protect_mode.asm en mémoire 
mov ax, 0x0000
mov es, ax
mov bx, 0x0500
mov ah, 0x02
mov al, 2
mov ch, 0
mov cl, 2
mov dh, 0
mov dl, 0x80

int 0x13

jmp 0x0000:0x0500

; Signature du bootloader:

times 510 - ($ - $$) db 0
dw 0xAA55