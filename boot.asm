; boot.asm - simple bootloader with dynamic kernel loading
; Assemble: nasm -f bin boot.asm -o bin/boot.bin

org 0x7C00          ; Boot sector address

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
; Load kernel dynamically
; -------------------------------
.load_kernel:
    mov si, kernel_sectors   ; pointer to kernel sector count
    lodsb                     ; load number of sectors into al
    mov cl, al                ; save sector count in cl

    mov bx, 0x8000            ; memory address to load kernel
    mov dh, 0                 ; head
    mov dl, [boot_drive]      ; boot drive
    mov ch, 0                 ; cylinder
    mov cl, 2                 ; start reading at sector 2

.read_sector:
    mov ah, 0x02              ; BIOS read sectors
    mov al, 1                 ; read 1 sector at a time
    int 0x13
    jc .disk_error
    add bx, 512               ; move memory pointer for next sector
    dec cl                     ; decrease remaining sectors
    jnz .read_sector

    jmp 0x0000:0x8000         ; jump to kernel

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
boot_drive db 0             ; BIOS sets this in DL
kernel_sectors db 3         ; number of sectors in kernel (can change)

; Boot signature
times 510-($-$$) db 0
dw 0xAA55
