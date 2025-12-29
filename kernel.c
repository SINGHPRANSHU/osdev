#include <stdint.h>

// ASM routines
extern void clear_screen(void);
extern void kprint_string(const char* str);

extern void kprint_string_c(const char* str);


void kernel_main() {
    // Clear screen first
    clear_screen();

    // Now print messages

    kprint_string_c("Hello from C kernel!\n");
    kprint_string_c("Using ASM kprint_string!\n");
    kprint_string_c("Protected mode works!\n");

    while (1) {
        asm volatile("hlt");
    }
}
