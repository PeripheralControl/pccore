// *********************************************************
//
//  File: pcriscv.v;   Peripheral Control based on a soft core RISC-V
//
//  This file contains the top module for a RISC-V based SOC.  External
//  to this file are the peripherals, a serial port, and the RISC-V
//  soft core.
//    This file is meant to be used with different FPGA families and
//  different FPGA boards.  Board specific I/O like buttons and LEDs
//  are in the first peripheral.  This board specific peripheral is
//  also responsible for managing any phase locked loops and clock
//  generation.
//
//  A board specific include file, brddefs.h, has defines to say
//  which pin to use for reset, how big RAM should be, and what to
//  use as the CPU clock.
//
//  IO  from 0x80000000 with 265 addr per peripheral.
//    Board IO (buttons and LEDs) 0x8000000 to 0x800000ff
//    Serial port at 0x80000100 (data) and 0x80000101 (status)
//  RAM from 00000000 up
//
// *********************************************************

// *********************************************************
// Copyright (c) 2026 Demand Peripherals, Inc.
//
// GNU LESSER GENERAL PUBLIC LICENSE
// Version 2.1, February 1999
//
// The source code contained herein is publicly released under the terms
// and conditions of the GNU Lesser Public License. No part of this source
// code may be reproduced or transmitted in any form or by any means,
// electronic or mechanical, including photocopying, recording, or any
// information storage and retrieval system in violation of the license
// under which the source code is released.
//
// The source code contained herein is free; it may be redistributed and/or
// modified in accordance with the terms of the GNU Lesser General Public
// License as published by the Free Software Foundation; either version 2.1
// of the GNU Lesser General Public License, or any later version.
//
// The source code contained herein is freely released WITHOUT ANY WARRANTY;
// without even the implied warranty of MERCHANTABILITY or FITNESS FOR A
// PARTICULAR PURPOSE.
//
// *********************************************************


// Peripheral Control RISC-v
module pcrisc (
    inout  [`BRD_MX_IO:0]  BRDIO,     // Board IO
    inout  [`MX_PCPIN:0]   PCPIN      // Peripheral Controller Pins (for Pmods)
);
    // 4096 32bit words = 16kB RAM
    // 16389 32bit words = 64kB RAM
    parameter MEM_SIZE = 8192;
    parameter CLOCK_FREQUENCY = 100000000;
    parameter UART_BAUD_RATE = 115200;



    //////////////////////////////////////////////////////////////////////
    // Set up clocks and reset.  Clocks are generated in the board.v file
    // Assert active high CPU reset after power up or on board reset
    //
    wire [`MXCLK:0] clocks; // Array of clock pulses from 10ns to 1 second
    wire clk_20m;           // 20 MHz clock
    wire cpu_clk;
    assign cpu_clk = clocks[`N10CLK];
    reg  [7:0] reset_count;

    initial
    begin
        reset_count = 8'hff;
    end
    always @(posedge cpu_clk)
    begin
`ifdef BRD_RESET
        if (BRDIO[`BRD_RESET] == 1)
            reset_count <= 8'hff;
        else
`endif
            reset_count <= (reset_count == 0) ? 0 : reset_count - 8'h1;
    end
    wire cpu_reset = (reset_count == 0) ? 0 : 1;
 

    //////////////////////////////////////////////////////////////////////
    // Picorv32 by Claire Xenia Wolf
    //
    wire addr_valid;
    wire rdata_ready;
    wire [31:0] cpu_rdata;
    wire cpu_read;
    wire cpu_write;
    wire [31:0] cpu_addr;
    wire [31:0] cpu_wdata;
    wire [3:0] cpu_wstrb;
    wire [31:0] cpu_intr;

    picorv32 picorv32_core (
        .clk         (clk_20m),
        .resetn      (~cpu_reset),
        .mem_valid   (addr_valid),
        .mem_ready   (rdata_ready),
        .mem_rdata   (cpu_rdata),
        .mem_la_read (cpu_read),
        .mem_la_write(cpu_write),
        .mem_la_addr (cpu_addr),
        .mem_la_wdata(cpu_wdata),
        .mem_la_wstrb(cpu_wstrb),
        .irq         (cpu_intr)
    );


    ///////////////////////////////////////////////////////////////////////
    // Address decoding.  There can be up to 32 peripherals starting at
    // 0x8000000 and ending at 0x800001fff.
    wire ram_cs;
    wire peri_cs;
    assign ram_cs = (~cpu_addr[31]);
    assign peri_cs = (cpu_addr[31:16] == 16'h8000);


    ///////////////////////////////////////////////////////////////////////
    // RAM 
    reg [31:0] ram [0:MEM_SIZE-1];
    reg [31:0] ram_rdata;
    initial $readmemh("firmware/firmware.hex", ram);

    always @(posedge cpu_clk) begin
        if (cpu_write && (cpu_addr >> 2) < MEM_SIZE) begin
            if (cpu_wstrb[0]) ram[cpu_addr >> 2][ 7: 0] <= cpu_wdata[ 7: 0];
            if (cpu_wstrb[1]) ram[cpu_addr >> 2][15: 8] <= cpu_wdata[15: 8];
            if (cpu_wstrb[2]) ram[cpu_addr >> 2][23:16] <= cpu_wdata[23:16];
            if (cpu_wstrb[3]) ram[cpu_addr >> 2][31:24] <= cpu_wdata[31:24];
        end
        else
            ram_rdata <= ram[cpu_addr >> 2];
    end


    //////////////////////////////////////////////////////////////////////
    // Peripherals
    //   The peripherals have an 8 bit data bus.  Each peripheral reserves
    // 256 locations and there are up to 32 peripherals so the address bus
    // is 13 bits wide.
    //
    wire peri_stall;                  // peri needs more time
    wire cs_io = (cpu_addr[31:16] == 16'h8000);
    wire [7:0] io_datout;             // data from the peripheral

    perirv peripherals(
        .CLK20M(clk_20m),             // System clk comes from clocks() in board.v
        .CLK(cpu_clk),                // CPU clock
        .RST(cpu_reset),              // CPU reset
        .ADR_I(cpu_addr[14:2]),       // CPU address mapped to byte oriented bus
        .CS_IO(cs_io),                // Address points to an IO device
        .DATIN_I(cpu_wdata[7:0]),     // 8-bit data into the peripherals
        .WE_I(cpu_write),             // Tells peripheral to take cpu data
        .DATOUT_O(io_datout),         // Data output from the peripherals to cpu
        .RD_I(cpu_read),              // Tells peripheral to assert its datout
        .STALL_O(peri_stall),         // Active high request for R/W wait cycles
        .CLOCKS(clocks),              // Clock pulses from 10ns to 1 second, from board file
        .INTR(cpu_intr),              // Interrupts from peripherals
        .BRDIO(BRDIO),                // Board IO
        .PCPIN(PCPIN));               // Peripheral Controller Pins (for Pmods)


    ///////////////////////////////////////////////////////////////////////
    // RAM / Peripheral mux
    assign cpu_rdata = (ram_cs) ? ram_rdata : {24'h0,io_datout};
    //assign rdata_ready = (ram_cs) ? 1'b1 : ~peri_stall;
    assign rdata_ready = 1'b1;

endmodule
