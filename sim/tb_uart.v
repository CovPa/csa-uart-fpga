
`timescale 1ns / 1ps
// =====================================================================
//  tb_uart.v  -  simple waveform testbench
//  Sends ONE byte (0xA5) through uart_tx, looped back into uart_rx.
//  Just open the waveform and look at tx, rx_data and rx_valid.
// =====================================================================
module tb_uart;
 
    localparam CLK_FREQ = 50_000_000;   // 50 MHz clock
    localparam BAUD     = 500_000;      // fast baud -> 100 clocks per bit
 
    reg        clk     = 0;
    reg        rst     = 1;
    reg        send    = 0;
    reg  [7:0] tx_data = 8'h00;
    wire       tx, busy;
    wire [7:0] rx_data;
    wire       rx_valid;
 
    // 50 MHz clock (20 ns period)
    always #10 clk = ~clk;
 
    uart_tx #(.BaudRate(BAUD), .ClockFreq(CLK_FREQ)) dut_tx (
        .clk(clk), .rst(rst),
        .send(send), .Tx_byte(tx_data),
        .tx(tx), .busy(busy)
    );
 
    uart_rx #(.BaudRate(BAUD), .ClockFreq(CLK_FREQ)) dut_rx (
        .clk(clk), .rst(rst),
        .rx(tx),                        // loopback
        .data_in(rx_data), .valid(rx_valid)
    );
 
    initial begin
        // Reset
        #100 rst = 0;
        #100;
 
        // Send one byte: 1010_0101
        tx_data = 8'hA5;
        send    = 1;
        #20 send = 0;                   // one-clock pulse
 
        // Wait for the frame to finish, then a little idle time
        wait (busy == 0);
        #5000;
        $finish;
    end
 
endmodule
