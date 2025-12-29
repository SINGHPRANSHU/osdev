; kernel.asm - simple kernel for testing
; NASM syntax, assemble: nasm -f bin kernel.asm -o bin/kernel.bin

org 0x8000          ; same address bootloader loads it to

start:
    mov si, msg
.print:
    lodsb
    cmp al, 0
    je $
    mov ah, 0x0E
    int 0x10
    jmp .print

msg db 'Hello from Kernel!',0
