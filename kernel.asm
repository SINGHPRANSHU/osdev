; kernel.asm - simple multi-line VGA kernel with correct newline
; nasm -f bin kernel.asm -o bin/kernel.bin

global clear_screen
global kprint_string
global kprint_char


;section .text
bits 32

global kprint_string_c
kprint_string_c:
    mov esi, [esp + 4] ; get argument from stack
    call kprint_string
    ret



clear_screen:
    mov edi, 0xB8000      ; VGA memory
    mov ecx, 2000          ; number of characters
    mov al, ' '            ; space character
    mov ah, 0x0F           ; white on black
.clear_loop:
    stosw                   ; write character + attribute
    loop .clear_loop
    mov dword [cursor], 0   ; reset cursor to top-left
    ret
; -------------------------------
; kprint_string: print null-terminated string
; expects pointer in SI
; -------------------------------
kprint_string:
    pusha
.next_char:
    lodsb                ; load byte from DS:SI into AL
    cmp al, 0
    je .done
    cmp al, 10           ; newline?
    je .newline
    call kprint_char
    jmp .next_char
.newline:
    mov eax, [cursor]    ; current cursor
    xor edx, edx
    mov ecx, 160         ; bytes per row
    div ecx              ; eax = current row, edx = column
    inc eax               ; next row
    mul ecx              ; eax = next row start offset
    mov [cursor], eax
    jmp .next_char
.done:
    popa
    ret

; -------------------------------
; kprint_char: print single character to VGA memory
; uses AL as character
; -------------------------------
kprint_char:
    pusha
    mov edi, 0xB8000
    add edi, [cursor]
    mov ah, 0x0F         ; white on black
    stosw                 ; write character+attribute
    add dword [cursor], 2 ; move cursor to next column
    popa
    ret

; -------------------------------
; Data
; -------------------------------


;msg1    db 'Hello, Kernel!', 10, 0
;msg2    db 'This is line 2', 10, 0
;msg3    db 'Protected mode works!', 10, 0

section .data
cursor  dd 0

; -------------------------------
; Pad to 3 sectors
; -------------------------------
; times 512*3-($-$$) db 0
