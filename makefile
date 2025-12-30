BIN = bin
BOOT = $(BIN)/boot.bin
SIZEASM = $(BIN)/kernel_size.o
ASMOBJ = $(BIN)/kernel.asm.o
CKERNEL = $(BIN)/kernel.bin
IMG = $(BIN)/disk.img

CC = x86_64-elf-gcc
LD = x86_64-elf-ld
OBJCOPY = x86_64-elf-objcopy
NASM = nasm

CFILES = kernel.c keyboard.c vga.c heap.c
COBJS  = $(patsubst %.c,$(BIN)/%.o,$(CFILES))

.PHONY: all clean run

all: $(BOOT) $(CKERNEL) $(IMG)

$(BIN):
	mkdir -p $@

$(BOOT): boot.asm | $(BIN)
	$(NASM) -f bin boot.asm -o $(BOOT)

$(ASMOBJ): kernel.asm | $(BIN)
	$(NASM) -f elf32 kernel.asm -o $(ASMOBJ)

$(BIN)/%.o: %.c | $(BIN)
	$(CC) -ffreestanding -m32 -c $< -o $@

$(SIZEASM): $(COBJS) $(ASMOBJ) | $(BIN)
	@TOTAL=0 ; \
	for f in $(COBJS) $(ASMOBJ); do \
	  SIZE=$$(stat -c %s "$$f" 2>/dev/null || stat -f %z "$$f") ; \
	  TOTAL=$$((TOTAL + SIZE)); \
	done ; \
	SECTORS=$$(( (TOTAL + 511) / 512 )); \
	echo "section .data" > $(BIN)/kernel_size.asm ; \
	echo "kernel_size db $$SECTORS" >> $(BIN)/kernel_size.asm ; \
	$(NASM) -f elf32 $(BIN)/kernel_size.asm -o $(SIZEASM)

$(CKERNEL): $(SIZEASM) $(COBJS) $(ASMOBJ)
	$(LD) -m elf_i386 -Ttext 0x8000 -o $(BIN)/kernel.elf $(SIZEASM) $(COBJS) $(ASMOBJ)
	$(OBJCOPY) -O binary $(BIN)/kernel.elf $(CKERNEL)

$(IMG): $(BOOT) $(CKERNEL)
	dd if=/dev/zero of=$(IMG) bs=512 count=2880
	dd if=$(BOOT) of=$(IMG) bs=512 count=1 conv=notrunc
	dd if=$(CKERNEL) of=$(IMG) bs=512 seek=1 conv=notrunc

run: $(IMG)
	qemu-system-i386 -fda $(IMG) -m 16M -serial stdio

clean:
	rm -rf $(BIN)
