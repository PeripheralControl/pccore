# *********************************************************
# Copyright (c) 2022 Demand Peripherals, Inc.
# 
# *********************************************************
VIVADO_PATH=/home/Xilinx/Vivado/2024.2/

default:
	@echo "Build targets include:"
	@echo "    serial -- host interface over a serial link"
	@echo "    riscv  -- SOC with a RISC-V processor"
	@echo

serial: build/pccore.bit
riscv:  build/pcrisc.bit


build/pccore.bit: perilist 
	# Link all the requested peripherals into one .v file
	mkdir -p build
	sed 's/^`/\#/' < brddefs.h > build/brddefs_c.h
	cp ../../peripherals/buildmain.c build
	gcc -o build/buildmain build/buildmain.c
	cat ../../interfaces/serial/protomain                    >  build/main.v
	cd build && ./buildmain ../perilist                      >> main.v
	#
	# Put all source files into on include file 
	echo "\`include \"../brddefs.h\""                        >  build/sources.v
	echo "\`include \"../../../peripherals/sysdefs.h\""      >> build/sources.v
	echo "\`include \"main.v\""                              >> build/sources.v
	echo "\`include \"../basys3.v\""                         >> build/sources.v
	echo "\`include \"../../../peripherals/clocks.v\""       >> build/sources.v
	echo "\`define BAUD_DEFAULT \`BAUD115200"                >> build/sources.v
	echo "\`include \"../../../interfaces/serial/hostserial.v\""   >> build/sources.v
	echo "\`include \"../../../interfaces/serial/slip.v\""         >> build/sources.v
	echo "\`include \"../../../interfaces/serial/crc.v\""          >> build/sources.v
	echo "\`include \"../../../interfaces/serial/busif.v\""        >> build/sources.v
	cat build/sources.tmp | sort | uniq                      >> build/sources.v
	#
	# Use Xilinx Vivado to compile the sources to a .bit file
	cd build && echo "\
		set design_name pccore ; \
		read_verilog { sources.v } ; \
		read_xdc ../basys3.xdc ; \
		synth_design -top pccore -part xc7a35tcpg236-1 ; \
		opt_design ; \
		place_design ; \
		route_design ; \
		report_utilization -file utilization.txt ; \
		report_timing_summary -file timing.txt ; \
		report_drc -file drc_report.txt ; \
	        write_verilog fulldesign.v ; \
		write_bitstream -force pccore.bit ; \
		quit  " | \
	$(VIVADO_PATH)/bin/vivado -mode tcl


build/pcrisc.bit: perilist
	# Link all the requested peripherals into one .v file
	mkdir -p build
	sed 's/^`/\#/' < brddefs.h > build/brddefs_c.h
	cp ../../peripherals/buildmain.c build
	gcc -o build/buildmain build/buildmain.c
	cat ../../interfaces/riscv/protorisc.v                    >  build/main.v
	cd build && ./buildmain ../perilist                      >> main.v
	#
	# Put all source files into one include file 
	mkdir -p build
	echo "\`include \"../brddefs.h\""                        >  build/sources.v
	echo "\`include \"../../../peripherals/sysdefs.h\""      >> build/sources.v
	echo "\`include \"../../../interfaces/riscv/pcrisc.v\""  >> build/sources.v
	echo "\`include \"../../../interfaces/riscv/picorv32.v\"" >> build/sources.v
	echo "\`include \"../../../peripherals/clocks.v\""       >> build/sources.v
	echo "\`include \"../../../peripherals/serialio.v\""     >> build/sources.v
	echo "\`define BAUD_DEFAULT \`BAUD460800"                >> build/sources.v
	echo "\`include \"../basys3.v\""                         >> build/sources.v
	echo "\`include \"../build/main.v\""                     >> build/sources.v
	cat build/sources.tmp | sort | uniq                      >> build/sources.v
	#
	# Use Xilinx Vivado to compile the sources to a .bit file
	cd build && echo "\
		set design_name pccore ; \
		read_verilog { sources.v } ; \
		read_xdc ../basys3.xdc ; \
		synth_design -top pcrisc -part xc7a35tcpg236-1 ; \
		opt_design ; \
		place_design ; \
		route_design ; \
		report_utilization -file utilization.txt ; \
		report_timing_summary -file timing.txt ; \
		report_drc -file drc_report.txt ; \
	        write_verilog fulldesign.v ; \
		write_bitstream -force pcrisc.bit ; \
		quit  " | \
	$(VIVADO_PATH)/bin/vivado -mode tcl
	grep "Slice LUTs" build/utilization.txt

install: build/pccore.bit
	openFPGALoader -b arty_a7_35t build/pccore.bit

flash: build/pccore.bit
	openFPGALoader -b arty_a7_35t --write-flash build/pccore.bit

clean:
	rm -rf build

