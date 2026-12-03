RISCV_TOOLCHAIN_DIR = /usr/bin
GCC = $(RISCV_TOOLCHAIN_DIR)/riscv64-unknown-elf-gcc
OBJ_DUMP = $(RISCV_TOOLCHAIN_DIR)/riscv64-unknown-elf-objdump
OBJ_COPY = $(RISCV_TOOLCHAIN_DIR)/riscv64-unknown-elf-objcopy
C_SRC_DIR =	.
ASM_SRC_DIR = .
LDS_SRC_DIR = . 
RESULT_DIR = .
MEM_SIZE = 1024

all: $(RESULT_DIR)/firmware.hex $(RESULT_DIR)/dumpfile

$(RESULT_DIR)/firmware.hex: $(RESULT_DIR)/firmware.bin
	riscv64-unknown-elf-objcopy --strip-unneeded -O verilog firmware.elf --verilog-data-width=4 firmware.hex

$(RESULT_DIR)/firmware.bin: $(C_SRC_DIR)/firmware.elf
	$(OBJ_COPY) -O binary $< $@

$(RESULT_DIR)/dumpfile: $(C_SRC_DIR)/firmware.elf
	$(OBJ_DUMP) -S -d main.o $^ > $@

$(C_SRC_DIR)/firmware.elf: $(C_SRC_DIR)/main.o $(ASM_SRC_DIR)/start.o link.lds
	$(GCC) -Og -mabi=ilp32 -march=rv32i -nostdlib -o $@ \
	 -Wl,--build-id=none,-Bstatic,-T,link.lds,-Map,$(RESULT_DIR)/firmware.map,--strip-debug \
	 $(ASM_SRC_DIR)/start.o $(C_SRC_DIR)/main.o -lgcc

$(C_SRC_DIR)/main.o: $(ASM_SRC_DIR)/main.c
	$(GCC) -c -mabi=ilp32 -march=rv32i -O0 -g --std=c99 -nostdlib -o $@ $<

$(ASM_SRC_DIR)/start.o: $(ASM_SRC_DIR)/start.S
	$(GCC) -c -mabi=ilp32 -march=rv32i -o $@ $<

clean:
	rm -f *.o dumpfile *.elf *.hex *.bin *.map
