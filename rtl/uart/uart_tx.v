`timescale 1ns / 1ps

module uart_tx #(
    parameter BaudRate = 9600,
    parameter ClockFreq = 50000000
)/*initialising known parameter values go get clock per bit*/ (
    input  wire clk,
    input  wire rst,
    input  wire [7:0] Tx_byte,// byte to transmit (the switches)
    input  wire send, // high to start a frame
    output reg tx = 1'b1, // serial line, idles high
    output wire busy
); // instanciating the values for inputs and outputs
    localparam integer ClocksPerBit = ClockFreq / BaudRate;// caluculation of clocksperbit
    localparam [1:0] IdleState = 2'd0, Start = 2'd1, Data = 2'd2, Stop = 2'd3;// setting values for each state that the Tx can be in

    // setting registers
    reg [ 1:0] state = IdleState;
    reg [15:0] clock_count = 0;
    reg [ 2:0] bit_index   = 0;
    reg [ 7:0] shreg  = 8'b0;// copy of Tx_byte held for the whole frame

    // defining what busy state is
    assign busy = (state != IdleState);

    // UARTTx implementation here
    always @(posedge clk or posedge rst) begin
        if (rst) begin // if the the uart is reseted
            state <= IdleState;
            clock_count <= 0;
            bit_index <= 0;
            tx <= 1'b1; // Idle state is high
        end
        else case(state) // else it goes into the state cases
            IdleState: begin // first state Idle
                tx <= 1'b1; // Idle state is high
                clock_count <= 0;
                bit_index <= 0;    // start every frame from bit 0
                if (send) begin
                    shreg <= Tx_byte; // latch the byte so it can't change mid-frame
                    state <= Start;   // goes into start block
                end
            end

            Start: begin // second state Start which begins with a low bit
                tx <= 1'b0; // Start bit is low
                if (clock_count < ClocksPerBit - 1) begin // bit divider: hold this bit for ClocksPerBit clocks
                    clock_count <= clock_count + 1;
                end else begin // start bit finished
                    clock_count <= 0;
                    state <= Data;
                end
            end

            Data: begin // send the 8 data bits, LSB first
                tx <= shreg[bit_index]; // Transmit data bit from the latched copy
                if (clock_count < ClocksPerBit - 1) begin // hold this bit for ClocksPerBit clocks
                    clock_count <= clock_count + 1;
                end else begin // this bit finished
                    clock_count <= 0;
                    if (bit_index < 7) begin
                        bit_index <= bit_index + 1; // move on to the next bit
                    end else begin
                        bit_index <= 0;
                        state <= Stop;          // all 8 bits sent
                    end
                end
            end

            Stop: begin
                tx <= 1'b1; // Stop bit is high
                if (clock_count < ClocksPerBit - 1) begin
                    clock_count <= clock_count + 1;
                end else begin
                    clock_count <= 0;
                    state <= IdleState; // Return to idle after stop bit
                end
            end
        endcase
    end
endmodule
