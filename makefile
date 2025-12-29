BIN_DIR = bin
BOOT = $(BIN_DIR)/boot.bin
KERNEL = $(BIN_DIR)/kernel.bin
IMG = $(BIN_DIR)/disk.img

all: $(BOOT) $(KERNEL) $(IMG)

$(BIN_DIR):
	mkdir -p $(BIN_DIR)

$(BOOT): boot.asm | $(BIN_DIR)
	nasm -f bin boot.asm -o $(BOOT)

$(KERNEL): kernel.asm | $(BIN_DIR)
	nasm -f bin kernel.asm -o $(KERNEL)

$(IMG): $(BOOT) $(KERNEL)
	# Create 1.44MB floppy image
	dd if=/dev/zero of=$(IMG) bs=512 count=2880
	# Write bootloader
	dd if=$(BOOT) of=$(IMG) bs=512 count=1 conv=notrunc
	# Write kernel after bootloader
	dd if=$(KERNEL) of=$(IMG) bs=512 seek=1 conv=notrunc

clean:
	rm -rf $(BIN_DIR)
