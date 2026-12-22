`timescale 1ns / 1ps

module uart_rx #(
    BaudRate  = 9600,
    ClockFreq = 50000000)(
        input wire clk,
        input wire rst,
        input wire rx,
        output reg [7:0]data_in = 8'b0,
        output reg valid = 1'b0
    );
    
    localparam ClocksPerBit = ClockFreq / BaudRate;
    localparam IdleState = 2'd0, Start = 2'd1, Data = 2'd2, Stop = 2'd3;

    reg rx_s1 = 1'b1,rx_s2 = 1'b1; // Synchronize the rx signal to the clk domain
    
 

    always @(posedge clk) begin
        rx_s1 <= rx;
        rx_s2 <= rx_s1;
    end 

    reg [1:0] state = IdleState;
    reg [15:0] clk_count = 0;
    reg [2:0] bit_index = 0;
    reg [7:0] shreg = 8'b0;

    always@(posedge clk ) begin
    valid <= 1'b0;
    if(rst)begin
        state <= IdleState;
        clk_count <= 0; 
        bit_index <= 0;     
    end
    else case(state)
    IdleState: begin // wait for the line to fall (start bit)
    clk_count <= 0;
    bit_index <= 0;  // <-- this line
    if (rx_s2 == 1'b0)
        state <= Start;
end
        Start: begin // wait half a bit to reach the MIDDLE of the start bit
                if (clk_count == ClocksPerBit/2 - 1) begin
                    clk_count <= 0;
                    // still low = real start bit; high = it was a glitch
                    state <= (rx_s2 == 1'b0) ? Data : IdleState;
                end
                else
                    clk_count <= clk_count + 1;
            end
 
            Data: begin // sample each data bit one full bit later = its middle
                if (clk_count == ClocksPerBit - 1) begin
                    clk_count        <= 0;
                    shreg[bit_index] <= rx_s2; // LSB arrives first
                    if (bit_index == 7)
                        state <= Stop; // all 8 bits received
                    else
                        bit_index <= bit_index + 1;
                end
                else
                    clk_count <= clk_count + 1;
            end

        Stop: begin 
            if(clk_count == ClocksPerBit - 1) begin
                clk_count <= 0; 
                state <= IdleState;
                if(rx_s2 == 1'b1) begin
                    data_in <= shreg;
                    valid <= 1'b1; // Data is valid
                end
            end 
            else
            clk_count <= clk_count + 1;
        end
        endcase
    end
endmodule