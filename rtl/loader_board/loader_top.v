`timescale 1ns / 1ps

module loader_top #(
    parameter ClockFreq = 100_000_000,// must match the boards clock frequency
    parameter BaudRate  = 9600, // must match the main board
    parameter GapBits   = 40 // quiet time between frames, in bit times
)(
    input  wire        clk,
    input  wire        rst,// active high
    input  wire [7:0]  sw,
    input  wire        btn_A, // hold to load the switches into A
    input  wire        btn_B,// hold to load the switches into B
    input  wire        btn_C, // hold to load the switches into C
    output wire        uart_tx_pin,
    output wire [15:0] led
);

    // switches and buttons are not in step with clk, so pass them through two flip flops
    reg [7:0] sw_s1 = 8'h00, sw_s2 = 8'h00;
    reg [2:0] btn_s1 = 3'b000, btn_s2 = 3'b000;
    always @(posedge clk) begin
        sw_s1  <= sw;                       sw_s2  <= sw_s1;
        btn_s1 <= {btn_C, btn_B, btn_A};    btn_s2 <= btn_s1;
    end

    // registers that hold the three operands
    // while a button is held its register follows the switches, so bounce does not matter
    reg [7:0] A = 8'h00, B = 8'h00, C = 8'h00;
    reg [2:0] loaded = 3'b000;  // remembers which operands have been loaded
    always @(posedge clk) begin
        if (rst) begin
            A <= 8'h00;
            B <= 8'h00;
            C <= 8'h00;
            loaded <= 3'b000;
        end else begin
            if (btn_s2[0]) begin A <= sw_s2; loaded[0] <= 1'b1; end
            if (btn_s2[1]) begin B <= sw_s2; loaded[1] <= 1'b1; end
            if (btn_s2[2]) begin C <= sw_s2; loaded[2] <= 1'b1; end
        end
    end

    //frame sender: A, B, C, gap, repeat 
    localparam integer ClocksPerBit = ClockFreq / BaudRate;
    localparam integer GapClks = ClocksPerBit * GapBits;
    localparam integer GW = $clog2(GapClks + 1);

    reg [1:0]    idx = 2'd0;          // which byte is next: 0 = A, 1 = B, 2 = C
    reg          in_gap = 1'b0;          // high during the quiet gap
    reg [GW-1:0] gap_count = 0;
    reg          busy_d = 1'b0;          // tx_busy one clock ago

    wire tx_busy;
    wire byte_done = busy_d & ~tx_busy;     // one clock pulse when a byte finishes

    // pick the byte to send
    wire [7:0] tx_byte = (idx == 2'd0) ? A :
                         (idx == 2'd1) ? B : C;

    // start the next byte when the tx is free, but leave one clock after a
    // byte finishes so idx has moved on first, and stay quiet during the gap
    wire send = ~tx_busy & ~busy_d & ~in_gap;

    always @(posedge clk) begin
        busy_d <= tx_busy;
        if (rst) begin
            idx <= 2'd0;
            in_gap <= 1'b0;
            gap_count <= 0;
        end else if (in_gap) begin
            if (gap_count == GapClks - 1) begin // gap finished, start a new frame from A
                gap_count <= 0;
                in_gap <= 1'b0;
            end else
                gap_count <= gap_count + 1;
        end else if (byte_done) begin
            if (idx == 2'd2) begin              // C was the last byte, go quiet
                idx    <= 2'd0;
                in_gap <= 1'b1;
            end else
                idx <= idx + 1;
        end
    end

    uart_tx #(.BaudRate(BaudRate), .ClockFreq(ClockFreq)) u_tx (
        .clk(clk),
        .rst(rst),
        .Tx_byte(tx_byte),
        .send(send),
        .tx(uart_tx_pin),
        .busy(tx_busy)
    ); // instanciates the tx file

    // LD0-LD7 show the switches, LD13/LD14/LD15 light once A/B/C have been loaded
    assign led[7:0] = sw_s2;
    assign led[12:8] = 5'b00000;
    assign led[15:13] = loaded;

endmodule
