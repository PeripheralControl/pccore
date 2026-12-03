// *********************************************************
// Copyright (c) 2026 Bob Smith
//
// *********************************************************
`include "../brddefs.h"


`timescale 1ns/1ns

module bootprompt_tb();
    reg    rx;
    reg    ck100mhz;
    reg    reset_in;
    inout  [`BRD_MX_IO:0]  BRDIO;     // Board IO 
    inout  [`MX_PCPIN:0]   PCPIN;     // Peripheral Controller Pins (for Pmods)
    wire   tx = BRDIO[`BRD_TX];
    assign BRDIO[`BRD_CLOCK] = ck100mhz;
    assign BRDIO[`BRD_RX] = rx;
    assign PCPIN[10] = reset_in;
    assign BRDIO[39:19] = 21'h155555;

    pcrisc main_dut(BRDIO, PCPIN);

    // generate the clock(s)
    initial  ck100mhz = 0;
    always   #5 ck100mhz = ~ck100mhz;
    always   #5 rx = tx;

    // Test the device
    initial
    begin
        $dumpfile ("bootprompt_tb.xt2");
        $dumpvars (0, bootprompt_tb);

        rx = 1;
        reset_in = 1;
        #100
        reset_in = 0;

        // Let the clock run for 20 ms.  This is enough
        // to load the first character of the boot prompt
        #2000000

        $finish;
    end
endmodule


module BUFG(I, O);
    input  I;
    output O;

    assign O = I;
endmodule

module DCM_SP(
      output CLK0,                       // 0 degree DCM CLK output
      output CLK180,                     // 180 degree DCM CLK output
      output CLK270,                     // 270 degree DCM CLK output
      output CLK2X,                      // 2X DCM CLK output
      output CLK2X180,                   // 2X, 180 degree DCM CLK out
      output CLK90,                      // 90 degree DCM CLK output
      output CLKDV,                      // Divided DCM CLK out (CLKDV_DIVIDE)
      output CLKFX,                      // DCM CLK synthesis out (M/D)
      output CLKFX180,                   // 180 degree CLK synthesis out
      output LOCKED,                     // DCM LOCK status output
      output PSDONE,                     // Dynamic phase adjust done output
      output STATUS,                     // 8-bit DCM status bits output
      input  CLKFB,                      // DCM clock feedback
      input  CLKIN,                      // Clock input (from IBUFG, BUFG or DCM)
      input  PSCLK,                      // Dynamic phase adjust clock input
      input  PSEN,                       // Dynamic phase adjust enable input
      input  PSINCDEC,                   // Dynamic phase adjust increment/decrement
      input  RST                         // DCM asynchronous reset input
   );

    assign CLKFX = CLKIN;

endmodule


module RAMB16_S9 (
        output  [7:0] DO,       // 8-bit Data Output
        output  DOP,            // 1-bit parity Output
        input   [10:0] ADDR,    // 11-bit Address Input
        input   CLK,            // Clock
        input   [7:0] DI,       // 8-bit Data Input
        input   DIP,            // 1-bit parity Input
        input   EN,             // RAM Enable Input
        input   SSR,            // Synchronous Set/Reset Input
        input   WE              // Write Enable Input
    );

    assign DO = 7'h55;
    assign DOP = 1'd1;
 
endmodule

