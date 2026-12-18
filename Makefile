PROJECT_NAME = rcore
TARGET_DIR = target/riscv64gc-unknown-none-elf
DEBUG_TARGET_DIR = $(TARGET_DIR)/debug
RELEASE_TARGET_DIR = $(TARGET_DIR)/release
BOOTLOADER_PATH = ../bootloader/rustsbi-qemu.bin
.PHONY: run debug gdb clean \
        $(DEBUG_TARGET_DIR)/$(PROJECT_NAME) \
        $(RELEASE_TARGET_DIR)/$(PROJECT_NAME)


run: $(RELEASE_TARGET_DIR)/$(PROJECT_NAME).bin
	qemu-system-riscv64 \
		-machine virt \
		-nographic \
		-bios $(BOOTLOADER_PATH) \
		-device loader,file=$(RELEASE_TARGET_DIR)/$(PROJECT_NAME).bin,addr=0x80200000

gdb: 
	riscv64-unknown-elf-gdb \
		-ex 'file $(DEBUG_TARGET_DIR)/$(PROJECT_NAME)' \
		-ex 'set arch riscv:rv64' \
		-ex 'target remote localhost:1234'
		
debug: $(DEBUG_TARGET_DIR)/$(PROJECT_NAME).bin
	qemu-system-riscv64 \
		-machine virt \
		-nographic \
		-bios $(BOOTLOADER_PATH) \
		-device loader,file=$(DEBUG_TARGET_DIR)/$(PROJECT_NAME).bin,addr=0x80200000 \
		-s -S

$(DEBUG_TARGET_DIR)/$(PROJECT_NAME).bin: $(DEBUG_TARGET_DIR)/$(PROJECT_NAME)
	rust-objcopy --strip-all $(DEBUG_TARGET_DIR)/$(PROJECT_NAME) -O binary $(DEBUG_TARGET_DIR)/$(PROJECT_NAME).bin

$(RELEASE_TARGET_DIR)/$(PROJECT_NAME).bin: $(RELEASE_TARGET_DIR)/$(PROJECT_NAME)
	rust-objcopy --strip-all $(RELEASE_TARGET_DIR)/$(PROJECT_NAME) -O binary $(RELEASE_TARGET_DIR)/$(PROJECT_NAME).bin

$(DEBUG_TARGET_DIR)/$(PROJECT_NAME):
	cargo build

$(RELEASE_TARGET_DIR)/$(PROJECT_NAME):
	cargo build --release

clean: 
	cargo clean
