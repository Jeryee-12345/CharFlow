CROSS_COMPILE ?= riscv-none-elf-
CC = $(CROSS_COMPILE)gcc
OBJCOPY = $(CROSS_COMPILE)objcopy
OBJDUMP = $(CROSS_COMPILE)objdump
SIZE = $(CROSS_COMPILE)size
CFLAGS = -march=rv32i -mabi=ilp32 -Os -g -ffreestanding -fno-builtin -fno-pic -msmall-data-limit=0 -Wall -Wextra -Werror -Iinclude
LDFLAGS = -nostdlib -nostartfiles -Wl,-T,linker.ld,-Map,build/firmware.map,--gc-sections -Wl,--no-relax
SOURCES = src/start.S src/main.c src/uart.c src/terminal.c
.PHONY: all clean
all: build/firmware.hex build/firmware.dis build/gowin_boot_storage.v
build:
	mkdir -p $@
build/firmware.elf: $(SOURCES) $(wildcard include/*.h) linker.ld Makefile | build
	$(CC) $(CFLAGS) $(CPPFLAGS) $(SOURCES) $(LDFLAGS) -o $@
	$(SIZE) $@
build/firmware.bin: build/firmware.elf
	$(OBJCOPY) -O binary $< $@
build/firmware.hex: build/firmware.bin ../scripts/bin_to_hex.py
	python3 ../scripts/bin_to_hex.py $< $@ --width 32 --depth 8192
build/firmware.dis: build/firmware.elf
	$(OBJDUMP) -d $< > $@
clean:
	rm -rf build

build/gowin_boot_storage.v: build/firmware.bin ../scripts/gowin_ram.py
	python3 ../scripts/gowin_ram.py $< $@
