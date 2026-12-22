`timescale 1ns / 1ps

module top_mboard1sboard #(
    parameter ClockFreq     = 100_000_000,// the clock frequency for the board
    parameter BaudRate      = 9600,// must match the loader board
    parameter GapBits       = 20, // quiet time that marks a new frame (loader sends 40)
    parameter LinkTimeoutMs = 50
)(
    input  wire        clk,
    input  wire        rst,
    input  wire [2:0]  mode,
    input  wire        rx, // from the loader board's uart_tx_pin
    output reg  [15:0] led = 16'h0000
);

    reg [2:0] m_s1 = 0, m_s2 = 0;
    always @(posedge clk) begin // synchronise the mode switches
        m_s1 <= mode;  m_s2 <= m_s1;
    end

    wire [7:0] rx_byte;
    wire       rx_valid;

    uart_rx #(.BaudRate(BaudRate), .ClockFreq(ClockFreq)) u_rx (
        .clk     (clk),
        .rst     (rst),
        .rx      (rx),
        .data_in (rx_byte),
        .valid   (rx_valid)
    ); // instanciating the uart receiver

    //  gap timer: counts the clocks since the last byte arrived
    localparam integer ClocksPerBit = ClockFreq / BaudRate;
    localparam integer GapClks      = ClocksPerBit * GapBits;
    localparam integer GW           = $clog2(GapClks + 1);

    reg [GW-1:0] gap_count = GapClks; // starts full, so the first byte counts as A
    always @(posedge clk) begin
        if (rst)                      gap_count <= GapClks;
        else if (rx_valid)            gap_count <= 0;
        else if (gap_count < GapClks) gap_count <= gap_count + 1;
    end
    wire new_frame = (gap_count == GapClks); // line was quiet long enough

    // sort the bytes into A, B and C 
    reg [1:0] idx = 2'd0;  // which byte is expected: 0 = A, 1 = B, 2 = C
    wire [1:0] pos = new_frame ? 2'd0 : idx;

    reg [7:0] A_tmp = 0, B_tmp = 0; // hold A and B until C arrives
    reg [7:0] A = 0, B = 0, C = 0; // operands the CSA uses
    reg       frame_done = 1'b0; // one clock pulse per complete frame

    always @(posedge clk) begin
        frame_done <= 1'b0;
        if (rst) begin
            idx <= 2'd0;
            A   <= 0;
            B   <= 0;
            C   <= 0;
        end else if (rx_valid) begin
            case (pos)
                2'd0: begin A_tmp <= rx_byte; idx <= 2'd1; end
                2'd1: begin B_tmp <= rx_byte; idx <= 2'd2; end
                default: begin // third byte: update all three together
                    A          <= A_tmp;
                    B          <= B_tmp;
                    C          <= rx_byte;
                    idx        <= 2'd0;
                    frame_done <= 1'b1;
                end
            endcase
        end
    end

    //link watchdog: is the loader board still sending frames
    localparam integer TimeoutClks = (ClockFreq / 1000) * LinkTimeoutMs;
    localparam integer TW          = $clog2(TimeoutClks + 1);

    reg [TW-1:0] idle = TimeoutClks; // starts timed out until a frame arrives
    always @(posedge clk) begin
        if (rst)                     idle <= TimeoutClks;
        else if (frame_done)         idle <= 0;
        else if (idle < TimeoutClks) idle <= idle + 1;
    end
    wire link_ok = (idle < TimeoutClks);

    wire [9:0] total;
    wire [9:0] cs_sum;// intermediate sum vector (zero-extended)
    wire [9:0] cs_carry;// carry vector, already shifted left by 1

    csa_adder3 u_csa (
        .a        (A),
        .b        (B),
        .c        (C),
        .cs_sum   (cs_sum),
        .cs_carry (cs_carry),
        .result   (total)
    ); // instanciating the CSA with the values from the loader board

    // this can display the total, A, B, C, carry and intermediate sum
    always @(posedge clk) begin
        case (m_s2)
            3'b000:  led[9:0] <= total; // final output
            3'b001:  led[9:0] <= cs_sum; // intermediate sum
            3'b010:  led[9:0] <= {2'b00, cs_carry[8:1]};// carry (unshifted)
            3'b011:  led[9:0] <= cs_carry;// carry << 1, as added
            3'b100:  led[9:0] <= {2'b00, A};
            3'b101:  led[9:0] <= {2'b00, B};
            3'b110:  led[9:0] <= {2'b00, C};
            default: led[9:0] <= total;
        endcase
        led[12:10] <= m_s2; // shows which mode is selected
        led[14:13] <= 2'b00;
        led[15]    <= link_ok; // on while frames are arriving from the loader board
    end

endmodule

