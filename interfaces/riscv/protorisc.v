
module perirv(
    output CLK20M,          // 20 MHz clock from clocks.v
    input  CLK,             // CPU clock
    input  RST,             // CPU reset
    input  [12:0] ADR_I,    // CPU address
    input  CS_IO,           // Addr points to an IO device
    input  [7:0] DATIN_I,   // Data into the peripherals
    input  WE_I,            // Tells peripheral to take datin
    output [7:0] DATOUT_O,  // Data output from the peripherals
    input  RD_I,            // Tells peripheral to assert datout
    output STALL_O,         // Active high request for access wait cycles
    output [`MXCLK:0] CLOCKS, // Array of clock pulses from 10ns to 1 second
    output [31:0] INTR,     // Interrupts - peri has data ready for host
    inout  [`BRD_MX_IO:0]  BRDIO,     // Board IO
    inout  [`MX_PCPIN:0]   PCPIN);    // Peripheral Controller Pins (for Pmods)


    ///////////////////////////////////////////////////////////////////////
    // Address decoding
    // There are up to 32 peripherals where each peripheral has a 'slot'.
    // This makes the slotid bits 12 to 8 of the input address.  Each slot
    // is given its own active high chip select line by the build system.
    wire [4:0] slotid;
    assign slotid = ADR_I[12:8];


    ///////////////////////////////////////////////////////////////////////
    // Timer interrupt
    //   Change M1 to M10 to go from 1 KHz interrupts to 100 Hz.
    assign irqtimer = CLOCKS[`M100CLK];


    ///////////////////////////////////////////////////////////////////////
    // Wishbone bus lines
    //
    wire CLK_O;                  // 20 MHz clock from fpga_board()
    wire [`MXCLK:0] bc0clocks;   // utility clock pulse from 10ns to 1 second
    wire WE_O;                   // transfer direction. Read=0; Write=1 to peri
    wire TGA_O;                  // ==1 if reg access, ==0 if poll !! unused in RISC-V !!
    wire cs_io;                  // ==1 if peripheral is target
    wire STALL_I;                // ==1 if target peripheral needs more clock cycles
    wire ACK_I;                  // ==1 if target peripheral claims the address
    wire [7:0] ADR_O;            // register addressed within a peripheral
    wire [7:0] bi0datin;         // wire into interface or CPU
    wire [7:0] bi0datout;        // Data OUT to the peripherals
    assign ADR_O = ADR_I[7:0];
    assign cs_io = CS_IO;
    assign DATOUT_O = bi0datin;
    assign bi0datout = DATIN_I;
    assign CLK20M = CLK_O;
    assign STALL_O = STALL_I;
    assign WE_O = WE_I;
    assign CLOCKS = bc0clocks;
    assign TGA_O = 1'b1;

   
    ///////////////////////////////////////////////////////////////////////
    // Interrupts
    // There are 32 interrupts but the first three are used by the timer and
    // instruction/bus errors.  Peripherals 0 to 28 are given CPU interrupts
    // 3 to 31.  The lines are listed here and the build system assigns
    // values at build time.  Unused lines are set to zero by the build.
    assign INTR[0] = irqtimer;
    assign INTR[1] = 1'b0;
    assign INTR[2] = 1'b0;


