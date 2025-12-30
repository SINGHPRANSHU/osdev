; kernel.asm - VGA routines + kernel entry
; nasm -f elf32 kernel.asm -o bin/kernel.asm.o

bits 32
global kernel_entry
extern kernel_main

; ----------------------------
; Kernel entry stub
; ----------------------------
kernel_entry:
    mov esp, 0x90000        ; set stack
    call clear_screen        ; clear VGA screen
    call kernel_main         ; call C kernel

.hang:
    cli
    hlt
    jmp .hang

; ----------------------------
; VGA routines
; ----------------------------
global clear_screen
global kprint_string
global kprint_char
global kprint_string_c

global kprint_at
kprint_at:
    ; stack: [esp] ret, [esp+4] str, [esp+8] row, [esp+12] col
    push ebp
    mov ebp, esp

    ; get arguments
    mov esi, [ebp + 8]   ; str
    mov edx, [ebp + 12]  ; row
    mov ecx, [ebp + 16]  ; col

    ; save current DS
    push ds
    mov ax, 0x10         ; data segment selector (adjust to your GDT)
    mov ds, ax

    mov edi, 0xB8000
    mov eax, edx
    imul eax, 80
    add eax, ecx
    shl eax, 1
    add edi, eax

.next_char_at:
    lodsb
    cmp al, 0
    je .done
    mov ah, 0x0F
    stosw
    jmp .next_char_at

.done:
    pop ds
    pop ebp
    ret




kprint_string_c:
    mov esi, [esp + 4]  ; get argument from stack
    call kprint_string
    ret

clear_screen:
    mov edi, 0xB8000
    mov ecx, 2000        ; 80*25 characters
    mov al, ' '
    mov ah, 0x0F
.clear_loop:
    stosw
    loop .clear_loop
    mov dword [cursor], 0
    ret

kprint_string:
    pusha
.next_char:
    lodsb
    cmp al, 0
    je .done
    cmp al, 10
    je .newline
    call kprint_char
    jmp .next_char
.newline:
    mov eax, [cursor]
    xor edx, edx
    mov ecx, 160
    div ecx
    inc eax
    mul ecx
    mov [cursor], eax
    jmp .next_char
.done:
    popa
    ret

kprint_char:
    pusha
    mov edi, 0xB8000
    add edi, [cursor]
    mov ah, 0x0F
    stosw
    add dword [cursor], 2
    popa
    ret


section .data
cursor dd 0
