#include "kernel.h"

void kernel_main(void) {
    clear_screen();

    int player1y = 10;
    int player2y = 10;
    int h = 5;

    int ball_x = 40;
    int ball_y = 12;
    int ball_dx = 1;
    int ball_dy = 1;

    kprint_at("starting kernel", 10, 0);

    delay_ms(500000);



    while (1) {
        clear_screen();

        // Player 1 paddle
        for (int i = player1y; i < player1y + h; i++) {
            kprint_at("H", i, 0);
        }

        // Player 2 paddle
        for (int i = player2y; i < player2y + h; i++) {
            kprint_at("H", i, 79);
        }

        // Move ball
        ball_x += ball_dx;
        ball_y += ball_dy;

        // Wall collision
        if (ball_y <= 0 || ball_y >= 24)
            ball_dy = -ball_dy;

        // Paddle collision
        if (ball_x == 1 && ball_y >= player1y && ball_y < player1y + h)
            ball_dx = 1;

        if (ball_x == 78 && ball_y >= player2y && ball_y < player2y + h)
            ball_dx = -1;

        // Reset ball if missed
        if (ball_x <= 0 || ball_x >= 79) {
            ball_x = 40;
            ball_y = 12;
            ball_dx = -ball_dx;
        }

        // Draw ball
        kprint_at("O", ball_y, ball_x);

        // Input
        uint8_t sc = kbd_get_scancode();
        char c = scancode_to_ascii(sc);

        if (c == 'w' && player1y > 0) player1y--;
        if (c == 's' && player1y < 20) player1y++;

        if (c == 'i' && player2y > 0) player2y--;
        if (c == 'k' && player2y < 20) player2y++;

        delay_ms(15000);
    }
}



void delay_ms(unsigned int ms) {
    for (unsigned int i = 0; i < ms * 1000; i++) {
        asm volatile("nop");
    }
}



