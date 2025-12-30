#include "kernel.h"


void kernel_main(void) {
    clear_screen();
    print_hello_3_times();
    kprint_at("Kernel started", 10, 10);
    // kprint_at("Another line!", 10, 20);

    // kprint_string_c("Type something:\n");

    delay_ms(500000);

    clear_screen();

    // Box* b = NewBox(1,1,1,1);
    // if (b == 0) {
    //     kprint_at("malloc did not work", 10, 10);
    // }

    while (1) {
        uint8_t sc = kbd_get_scancode();
        char c = scancode_to_ascii(sc);
        if (c) kprint_char(c);
    }
}


void delay_ms(unsigned int ms) {
    for (unsigned int i = 0; i < ms * 1000; i++) {
        asm volatile("nop");
    }
}



