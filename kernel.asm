; kernel.asm - simple kernel that prints a message
; Assemble: nasm -f bin kernel.asm -o bin/kernel.bin

org 0x8000                ; must match bootloader jump

start:
    mov si, msg
.print:
    lodsb
    cmp al, 0
    je $
    mov ah, 0x0E
    int 0x10
    jmp .print

msg db 'Kernel loaded dynamically!',0

; pad to multiple of 512 bytes if necessary
times 512*3-($-$$) db 0    ; pad to 3 sectors
