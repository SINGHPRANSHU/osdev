; kernel.asm
; nasm -f bin kernel.asm -o bin/kernel.bin

org 0x8000
bits 32

kernel_size db 3    ; total sectors including first

start:
    mov ax, 0x10
    mov ds, ax
    mov es, ax

    mov edi, 0xB8000
    mov eax, 0x1F4B1F4F  ; 'OK' in top-left
    stosd

hang:
    hlt
    jmp hang

times 512*3-($-$$) db 0
