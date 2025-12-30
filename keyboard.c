#include "kernel.h"

uint8_t key_state[128];

char kbd_get_scancode(void) {
    if ((inb(0x64) & 1) == 0) return 0;
    return inb(KBD_PORT);
}

char scancode_to_ascii(uint8_t sc) {
    static const char map[128] = {
        0, 27, '1','2','3','4','5','6','7','8','9','0','-','=', '\b',
        '\t','q','w','e','r','t','y','u','i','o','p','[',']','\n',
        0, 'a','s','d','f','g','h','j','k','l',';','\'','`', 0,
        '\\','z','x','c','v','b','n','m',',','.','/',0, '*',0,
        ' ',0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    };
    if (sc >= 128) return 0;
    return map[sc];
}

void keyboard_poll(void) {
    uint8_t sc = kbd_get_scancode();
    if (sc == 0) return;  // no key pressed

    if (sc & 0x80) {
        // Key released
        key_state[sc & 0x7F] = 0;
    } else {
        // Key pressed
        key_state[sc] = 1;
    }
}
