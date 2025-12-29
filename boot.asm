; boot.asm - simple bootloader to load kernel
; NASM syntax, assemble: nasm -f bin boot.asm -o bin/boot.bin

org 0x7C00           ; Boot sector address

start:
    cli
    xor ax, ax
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov sp, 0x7C00
    sti

    ; Print bootloader message
    mov si, boot_msg
.print_char:
    lodsb
    cmp al, 0
    je .load_kernel
    mov ah, 0x0E
    int 0x10
    jmp .print_char

; -------------------------------
; Load kernel from disk
; -------------------------------
.load_kernel:
    mov bx, 0x8000      ; memory address to load kernel
    mov dh, 0           ; head
    mov dl, [boot_drive]; boot drive
    mov ch, 0           ; cylinder
    mov cl, 2           ; sector 2 (first sector after bootloader)
    mov al, KERNEL_SECTORS ; number of sectors to read
    mov ah, 0x02        ; BIOS read sectors
    int 0x13
    jc .disk_error       ; jump if error

    jmp 0x0000:0x8000   ; jump to kernel

.disk_error:
    mov si, err_msg
.print_err:
    lodsb
    cmp al, 0
    je $
    mov ah, 0x0E
    int 0x10
    jmp .print_err

boot_msg db 'Bootloader running...',0
err_msg  db 'Disk read error!',0
boot_drive db 0          ; BIOS sets this in DL
KERNEL_SECTORS equ 10    ; Change this depending on kernel size (in sectors)

; Boot signature
times 510-($-$$) db 0
dw 0xAA55
