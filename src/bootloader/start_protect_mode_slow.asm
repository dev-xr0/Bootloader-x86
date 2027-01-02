[ bits 16 ]
[ org 0x0500 ]

main:

    call wait_one_second
    call wait_one_second
    call wait_one_second
    call wait_one_second
    call wait_one_second
    call wait_one_second
    call wait_one_second

    call clear_screen_bios

    call wait_one_second

    mov si, starting_os_string
    mov bl, 0x07
    call print_string_bios
    times 2 call new_line_bios

    call wait_one_second

    mov si, move_kernel_code_string
    mov bl, 0
    call print_string_status_bios

    call wait_one_second

    mov bl, 1
    call print_string_status_bios

    call wait_one_second

    mov si, define_gdt_string
    mov bl, 0
    call print_string_status_bios

    call wait_one_second

    lgdt [gdt_table]

    call wait_one_second

    mov bl, 1
    call print_string_status_bios

    call wait_one_second

    mov si, enable_protect_mode_string
    mov bl, 0
    call print_string_status_bios

    call wait_one_second

    call clear_screen_bios

    call wait_one_second

    cli

    mov eax, cr0
    or eax, 1
    mov cr0, eax

    jmp 0x08:protect_mode_section

protect_mode_section:
    [ bits 32 ]
    call 0x0900

[ bits 16 ]

; Fonctions :

; print_string_status_bios
; Afficher un caractère via le mode texte du bios
;
; Paramètres:
;   bl = état souhaité: en cours (0) et terminé (1)
;   si = adresse du début de la string (état 0 uniquement)
;
; Valeur de retour : Aucune
;
print_string_status_bios:
    cmp bl, 0
    je .in_progress_status
    cmp bl, 1
    je .done_status
    ret
.in_progress_status:
    mov bl, 0x07
    call print_string_bios
    mov si, bracket_open_string
    call print_string_bios
    mov bl, 0x0E
    mov si, in_progress_status_string
    call print_string_bios
    mov bl, 0x07
    mov si, bracket_close_string
    call print_string_bios
    ret
.done_status:
    mov bl, 1
    mov ax, 10
    call move_cursor
    mov si, done_status_string
    mov bl, 0x0A
    call print_string_bios
    mov si, bracket_close_string
    mov bl, 0x07
    call print_string_bios
    mov cx, 6
    call .done_loop_space
    mov bl, 1
    mov ax, 6
    call move_cursor
    call new_line_bios
    ret
.done_loop_space:
    mov al, 0x20
    mov bl, 0x07
    push cx
    call print_character_bios
    pop cx
    loop .done_loop_space
    ret

; print_string_bios
; Afficher un chaine de caractère via le mode texte du bios
;
; Paramètres:
;   si = adresse du début de la chaine de caractère
;   bl = couleur de la chaine de caractère à afficher
;
; Valeur de retour : Aucune
;

print_string_bios:
    mov al, [si]
    cmp al, 3
    je .return
    push bx
    call print_character_bios
    pop bx
    inc si
    jmp print_string_bios
.return:
    ret

; print_character_bios
; Afficher un caractère via le mode texte du bios
;
; Paramètres:
;   al = caractère à afficher en ASCII
;   bl = couleur du caractère à afficher
;
; Valeur de retour : Aucune
;
print_character_bios:
    mov ah, 0x09
    mov bh, 0
    mov cx, 1
    call int_video_bios
    mov bl, 0
    mov ax, 1
    call move_cursor
    ret

; move_cursor
; Faire avancer ou reculer le curseur via le mode texte du bios
;
; Parametres:
;   bl = choisir d'avancer (0) ou de reculer (1)
;   ax = nombre de fois
;
; Valeur de retour : Aucune
;
move_cursor:
    push ax
    call .get_cursor_position
    pop cx
    cmp bl, 0
    je .move_forward
    cmp bl, 1
    je .move_back
    ret

.get_cursor_position:
    mov bh, [page_number]
    mov ah, 0x03
    call int_video_bios
    ret
.set_cursor_position:
    mov bh, [page_number]
    mov ah, 0x02
    call int_video_bios
    ret

.move_forward:
    cmp dl, 79
    je .new_line_forward
    add dl, 1
.ret_from_space_forward:
    loop .move_forward
    jmp .set_cursor_position
.new_line_forward:
    mov dl, 0
    inc dh
    jmp .ret_from_space_forward

.move_back:
    cmp dl, 0
    je .change_line_back
    sub dl, 1
.ret_from_space_back:
    loop .move_back
    jmp .set_cursor_position
.change_line_back:
    mov dl, 79
    dec dh
    jmp .ret_from_space_back

; clear_screen_bios
; Effacer l'écran du bios et positionner le curseur au debut de l'écran (0; 0)
;
; Parametres: Aucun
;
; Valeur de retour : Aucune
;
clear_screen_bios:
    mov ah, 0x06
    mov al, 0
    mov bh, 0x07
    mov cx, 0x00
    mov dl, 79
    mov dh, 24
    call int_video_bios
    mov ah, 0x02
    mov bh, [page_number]
    mov dl, 0
    mov dh, 0
    call int_video_bios
    ret

; new_line_bios
; Saut de ligne du curseur
;
; Parametres: Aucun
;
; Valeur de retour : Aucune
;
new_line_bios:
    mov bh, [page_number]
    mov ah, 0x0E
    mov al, 0x0A
    call int_video_bios
    mov bh, [page_number]
    mov ah, 0x0E
    mov al, 0x0D
    call int_video_bios
    ret

; int_video_bios
; Appeler l'interuption du bios lié à l'affichage
;
; Parametres: Aucun
;
; Valeur de retour : Aucune
;
int_video_bios:
    int 0x10
    ret

; wait_one_second
; Attendre 1 seconde
;
; Parametres: Aucun
;
; Valeur de retour : Aucune
;
wait_one_second:
    mov ah, 0x86
    mov cx, 0x000F
    mov dx, 0X4240
    int 0x15
    ret

; Données :

page_number:
    db 0

new_line_string:
    db 0x0A, 0x0D, 3

bracket_open_string:
    db " [ ", 3
bracket_close_string:
    db " ]", 3

in_progress_status_string:
    db "En cours", 3
done_status_string:
    db "OK", 3

starting_os_string:
    db "--- Lancement de l'OS ---", 3

move_kernel_code_string:
    db "Chargement du code du noyau en memoire", 3
define_gdt_string:
    db "Definition de la GDT", 3
enable_protect_mode_string:
    db "Passage en mode protege", 3


; GDT pour un noyau sous 32 bits en format "basic flat model"
gdt_start:
    dq 0
gdt_code_kernel:
    dw 0xFFFF
    dw 0x0000
    db 0x00
    db 0b10011010
    db 0b11001111
    db 0x00
gdt_data_kernel:
    dw 0xFFFF
    dw 0x0000
    db 0x00
    db 0b10010010
    db 0b11001111
    db 0x00
gdt_code_app:
    dw 0xFFFF
    dw 0x0000
    db 0x00
    db 0b11111110
    db 0b11001111
    db 0x00
gdt_data_app:
    dw 0xFFFF
    dw 0x0000
    db 0x00
    db 0b11110110
    db 0b11001111
    db 0x00
gdt_end:

gdt_table:
    dw gdt_end - gdt_start - 1
    dd gdt_start

times 1024 - ($ - $$) db 0
