//////////////////////////////////////////////////////////////////////////
//
//  File: console.v;   Simple serial port console that is a wrapper 
//                     around the RVX_UART
//
//  Registers are
//    Addr=0    Data out
//
// NOTES:
//
/////////////////////////////////////////////////////////////////////////
module console(CLK_I,RST,WE_I,TGA_I,STB_I,ADR_I,STALL_O,ACK_O,IRQ_O,DAT_I,DAT_O,clocks,BRDIO,PCPIN);
    input  CLK_I;            // system clock
    input  RST;              // system reset
    input  WE_I;             // direction of this transfer. Read=0; Write=1
    input  TGA_I;            // ==1 if reg access, ==0 if poll
    input  STB_I;            // ==1 if this peri is being addressed
    input  [7:0] ADR_I;      // address of target register
    output STALL_O;          // ==1 if we need more clk cycles to complete
    output ACK_O;            // ==1 if we claim the above address
    output IRQ_O;            // ==1 if data ready for host
    input  [7:0] DAT_I;      // Data INto the peripheral;
    output [7:0] DAT_O;      // Data OUTput from the peripheral, = DAT_I if not us.
    input  [`MXCLK:0] clocks; // Array of clock pulses from 10ns to 1 second
    inout  [`BRD_MX_IO:0]  BRDIO;     // Board IO (including Rx and Tx lines)
    inout  [`MX_PCPIN:0]   PCPIN;     // Peripheral Controller Pins (for Pmods)

    wire   txbuffull;             // room to send next character ==1
    wire   rxbuffull;             // input character is available ==0
    wire   [7:0] rxchar;          // input character
    wire   myaddr = (STB_I) & (ADR_I[7:2] == 0);
    wire   readstrobe = myaddr & (ADR_I[1:0] == 2'h1) & ~WE_I;

`ifndef BAUD_DEFAULT
`define BAUD_DEFAULT 2'b00
`endif

    hosttx hostTX(
        .clk(CLK_I),              // system clock
        .strobe(STB_I & WE_I),    // true on full valid command
        .buffull(txbuffull),      // ==1 if FIFO can not take more characters
        .datin(DAT_I),            // Data toward the host
        .txd(BRDIO[`BRD_TX]),     // output line
        .baudrate(`BAUD_DEFAULT)); // divider of 460K to get bit rate

    hostrx hostRX(
        .clk(CLK_I),              // system clock
        .rxd(BRDIO[`BRD_RX]),     // input line
        .byteout(rxchar),         // Data from the serial port
        .ready_(rxbuffull),       // active low, data at byteout is valid
        .ack_(~readstrobe),       // system is reading byteout
        .baudrate(`BAUD_DEFAULT)); // divider of 460K to get bit rate


    // Loop in-to-out where appropriate
    assign DAT_O = (~myaddr) ? DAT_I :
                   (~WE_I && (ADR_I[1:0] == 2'h1)) ? rxchar :
                   (~WE_I && (ADR_I[1:0] == 2'h2)) ? {7'h0, ~txbuffull} :
                   (~WE_I && (ADR_I[1:0] == 2'h3)) ? {7'h0, ~rxbuffull} :
                   0;

    assign STALL_O = 0;
    assign ACK_O = myaddr;
    assign IRQ_O = ~rxbuffull;   // Interrupt on received character

endmodule

