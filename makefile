BIN = bin
BOOT = $(BIN)/boot.bin
KERNEL = $(BIN)/kernel.bin
IMG = $(BIN)/disk.img

all: $(BOOT) $(KERNEL) $(IMG)

$(BIN):
	mkdir -p $(BIN)

$(BOOT): boot.asm | $(BIN)
	nasm -f bin boot.asm -o $(BOOT)

$(KERNEL): kernel.asm | $(BIN)
	nasm -f bin kernel.asm -o $(KERNEL)

$(IMG): $(BOOT) $(KERNEL)
	dd if=/dev/zero of=$(IMG) bs=512 count=2880
	dd if=$(BOOT) of=$(IMG) bs=512 count=1 conv=notrunc
	dd if=$(KERNEL) of=$(IMG) bs=512 seek=1 conv=notrunc

clean:
	rm -rf $(BIN)
