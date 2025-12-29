BIN = bin
BOOT = $(BIN)/boot.bin
SIZEASM = $(BIN)/kernel_size.o
ASMOBJ = $(BIN)/kernel_asm.o
CKERNEL = $(BIN)/kernel.bin
IMG = $(BIN)/disk.img

CC = x86_64-elf-gcc
LD = x86_64-elf-ld
OBJCOPY = x86_64-elf-objcopy
NASM = nasm

.PHONY: all clean run

all: $(BOOT) $(CKERNEL) $(IMG)

# Create bin folder
$(BIN):
	mkdir -p $@

# Bootloader
$(BOOT): boot.asm | $(BIN)
	$(NASM) -f bin boot.asm -o $(BOOT)

# Assemble ASM routines
$(ASMOBJ): kernel.asm | $(BIN)
	$(NASM) -f elf32 kernel.asm -o $(ASMOBJ)

# Generate kernel_size.o dynamically (counts both C kernel + ASM)
$(SIZEASM): kernel.c $(ASMOBJ) | $(BIN)
	@# Compile C kernel
	$(CC) -ffreestanding -m32 -c kernel.c -o $(BIN)/kernel.o
	@# Compute total size: C kernel + ASM routines
	@SIZE_C=$$(stat -f%z $(BIN)/kernel.o) ; \
	SIZE_A=$$(stat -f%z $(ASMOBJ)) ; \
	TOTAL=$$((SIZE_C + SIZE_A)) ; \
	SECTORS=$$(( (TOTAL + 511) / 512 )) ; \
	# Generate kernel_size.asm
	echo "section .data" > $(BIN)/kernel_size.asm ; \
	echo "kernel_size db $$SECTORS" >> $(BIN)/kernel_size.asm
	@# Assemble kernel_size.asm
	$(NASM) -f elf32 $(BIN)/kernel_size.asm -o $(SIZEASM)

# Link everything
$(CKERNEL): $(SIZEASM) $(BIN)/kernel.o $(ASMOBJ)
	$(LD) -m elf_i386 -Ttext 0x8000 -o $(BIN)/kernel.elf $(SIZEASM) $(BIN)/kernel.o $(ASMOBJ)
	$(OBJCOPY) -O binary $(BIN)/kernel.elf $(CKERNEL)

# Create floppy image
$(IMG): $(BOOT) $(CKERNEL)
	dd if=/dev/zero of=$(IMG) bs=512 count=2880
	dd if=$(BOOT) of=$(IMG) bs=512 count=1 conv=notrunc
	dd if=$(CKERNEL) of=$(IMG) bs=512 seek=1 conv=notrunc

# Run in QEMU
run: $(IMG)
	qemu-system-i386 -fda $(IMG) -m 16M -serial stdio

# Clean build
clean:
	rm -rf $(BIN)
