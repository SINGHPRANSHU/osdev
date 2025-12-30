// #include "kernel.h"

// uint8_t kernel_heap[HEAP_SIZE];  // actual definition
// size_t heap_index = 0;           // actual definition + init

// void* kmalloc(size_t size) {
//     if (heap_index + size > HEAP_SIZE) return 0; // out of memory
//     void* ptr = &kernel_heap[heap_index];
//     heap_index += size;
//     return ptr;
// }
