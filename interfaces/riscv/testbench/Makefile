# *********************************************************
# Copyright (c) 2026 Bob Smith
# 
# *********************************************************

# Makefile to run Verilog tests for some of the peripherals


default: bootprompt.xt2

bootprompt.xt2: bootprompt_tb.v 
	cp ../brddefs.h .
	iverilog ../build/sources.v bootprompt_tb.v
	vvp a.out -lxt2

clean:
	rm -rf a.out bootprompt_tb.xt2 brddefs.h

