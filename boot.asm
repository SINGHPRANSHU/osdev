; boot.asm - loads kernel and enters protected mode
; nasm -f bin boot.asm -o bin/boot.bin

org 0x7C00
bits 16

start:
    cli
    xor ax, ax
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov sp, 0x7C00

    ; Enable A20
    in al, 0x92
    or al, 2
    out 0x92, al

    ; ----------------------------
    ; Load FIRST kernel sector (sector 2)
    ; ----------------------------
    mov dl, 0x00        ; floppy (0x80 = HDD)
    mov ch, 0
    mov dh, 0
    mov cl, 2
    mov bx, 0x8000
    call read_sector

    ; Get kernel size (first byte)
    mov si, 0x8000
    mov al, [si]       ; kernel_size
    dec al             ; first sector already loaded
    jz enter_pm

    ; ----------------------------
    ; Load remaining sectors dynamically
    ; ----------------------------
    mov bx, 0x8200
    mov cl, 3          ; second sector
load_loop:
    call read_sector
    add bx, 512
    inc cl
    dec al
    jnz load_loop

enter_pm:
    ; Load GDT
    lgdt [gdt_desc]

    ; Enter protected mode
    mov eax, cr0
    or eax, 1
    mov cr0, eax

    ; Far jump to protected mode entry
    jmp 0x08:pm_entry

read_sector:
    mov ah, 0x02
    mov al, 1
    int 0x13
    jc $               ; halt if disk error
    ret

; ----------------------------
; GDT
; ----------------------------
gdt_start:
    dq 0x0000000000000000
    dq 0x00CF9A000000FFFF
    dq 0x00CF92000000FFFF
gdt_end:

gdt_desc:
    dw gdt_end - gdt_start - 1
    dd gdt_start

; ----------------------------
; Protected mode entry
; ----------------------------
bits 32
pm_entry:
    mov ax, 0x10
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov esp, 0x90000       ; set stack for kernel

    ; Jump to kernel_entry in ASM
    jmp 0x8001

times 510-($-$$) db 0
dw 0xAA55
