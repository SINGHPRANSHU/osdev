#ifndef KERNEL_H
#define KERNEL_H

#include <stdint.h>
#include <stddef.h>

// ASM routines
extern void clear_screen(void);
extern void kprint_char(char c);
extern void kprint_string(const char* str);
extern void kprint_string_c(const char* str);
extern void kprint_at(const char* str, uint32_t row, uint32_t col);

// C routines
void print_hello_3_times(void);
char kbd_get_scancode(void);
char scancode_to_ascii(uint8_t sc);

void delay_ms(unsigned int ms);


void* kmalloc(size_t size);

// I/O ports
static inline uint8_t inb(uint16_t port) {
    uint8_t ret;
    asm volatile("inb %1, %0" : "=a"(ret) : "Nd"(port));
    return ret;
}

static inline void io_wait(void) {
    asm volatile("outb %%al, $0x80" : : "a"(0));
}

#define HEAP_SIZE 1024

extern uint8_t kernel_heap[HEAP_SIZE];
extern size_t heap_index;

#define KBD_PORT 0x60

typedef struct Box {
    unsigned int height;
    unsigned int width;
    unsigned int x;
    unsigned int y;
} Box;

Box* NewBox(unsigned int h, unsigned int w, unsigned int x, unsigned int y);

#endif
