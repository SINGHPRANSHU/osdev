#include "kernel.h"


Box* NewBox(unsigned int h, unsigned int w, unsigned int x, unsigned int y) {
    Box* b = (Box*) kmalloc(sizeof(Box));
    if (!b) return 0; // allocation failed
    b->height = h;
    b->width = w;
    b->x = x;
    b->y = y;
    return b;
}
