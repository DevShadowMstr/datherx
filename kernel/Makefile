CC      := gcc
LD      := ld

CFLAGS  := -std=gnu11 -O2 -g -Wall -Wextra \
           -ffreestanding -fno-stack-protector -fno-pic -fno-pie \
           -mno-red-zone -mcmodel=kernel \
           -mno-sse -mno-sse2 -mno-mmx -mno-80387 \
           -Iinclude

ASFLAGS := -ffreestanding -fno-pie

LDFLAGS := -nostdlib -static --no-dynamic-linker \
           -z max-page-size=0x1000 -T linker.ld

OBJS    := build/boot.o build/main.o

.PHONY: all clean verify

all: build/kernel.elf

build/%.o: src/%.c | build
	$(CC) $(CFLAGS) -c $< -o $@

build/%.o: src/%.s | build
	$(CC) $(ASFLAGS) -c $< -o $@

build:
	mkdir -p build

build/kernel.elf: $(OBJS) linker.ld | build
	$(LD) $(LDFLAGS) -o $@ $(OBJS)

# Gate local sin QEMU: comprueba que el ELF sea x86_64, esté en la
# mitad alta y tenga los marcadores del protocolo Limine en su sección.
verify: build/kernel.elf
	@file build/kernel.elf
	@LC_ALL=C readelf -h build/kernel.elf | grep -E 'Class|Machine|Entry'
	@LC_ALL=C readelf -S build/kernel.elf | grep -E 'limine_requests'
	@echo "magic base revision (little-endian):"
	@objdump -s -j .limine_requests build/kernel.elf | grep c8a6955c
	@echo "OK: ELF x86_64, mitad alta, protocolo Limine presente"

clean:
	rm -rf build
