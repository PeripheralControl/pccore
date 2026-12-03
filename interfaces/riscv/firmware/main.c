#include <stdio.h>
#include <stdint.h>

#define BASYS3_SWS 0x80000000
#define UART0_BASE 0x80000400

typedef struct
{
    volatile uint32_t WDATA;    // Write Data offset: 0x00
    volatile uint32_t RDATA;    // Read Data offset: 0x04
    volatile uint32_t TXREADY;  // Ready offset: 0x08
    volatile uint32_t RXREADY;  // RX Status 0x0c
} UartController;
UartController *uart = (UartController *) UART0_BASE;


void uart_putc(char c)
{
    while (uart->TXREADY == 0)   // Wait until the FIFO holding register is empty
        ;
    uart->WDATA = c;             // Write character to transmitter register
}


void uart_puts(const char *str)
{
    while (*str) {               // Loop until value at string pointer is zero
        uart_putc(*str++);       // Write the character and increment pointer
    }
}


void main()
{
    uart->WDATA = 0;
    uart_puts("\nPeriCtrl RISCV\n");

    while(1)
        ;
}


// Interrupt entry point for all interrupts
uint32_t *irq_handler(uint32_t *regs, uint32_t irqs)
{
    char c;

    // timer ?
    if ((irqs & (1<<0)) != 0) {
    }

    // illegal instruction ?
    if ((irqs & (1<<1)) != 0) {
    }

    // bus error ?
    if ((irqs & (1<<2)) != 0) {
    }

    // Button press on FPGA board ?
    if ((irqs & (1<<3)) != 0) {
        // a read clears the interrupt
        c = *((volatile uint8_t *)(BASYS3_SWS));  // fpga board buttons
    }

    // RX character from host ?
    if ((irqs & (1<<4)) != 0) {
        // a read clears the interrupt
        c = uart->RDATA;
        while (uart->TXREADY == 0)
            ;
        // echo character back to host
        uart->WDATA = c;
    }

    return(regs);
}


