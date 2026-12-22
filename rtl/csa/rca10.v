`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 08.11.2026 15:29:36
// Design Name: 
// Module Name: RCA
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


// 10 bit ripple carry adder
module rca10 (
    input  wire [9:0] x,
    input  wire [9:0] y,
    input  wire       cin,
    output wire [9:0] sum,
    output wire       cout
);
    wire [10:0] carry;

    assign carry[0] = cin;

    full_adder fa0 (.a(x[0]), .b(y[0]), .cin(carry[0]), .sum(sum[0]), .cout(carry[1]));
    full_adder fa1 (.a(x[1]), .b(y[1]), .cin(carry[1]), .sum(sum[1]), .cout(carry[2]));
    full_adder fa2 (.a(x[2]), .b(y[2]), .cin(carry[2]), .sum(sum[2]), .cout(carry[3]));
    full_adder fa3 (.a(x[3]), .b(y[3]), .cin(carry[3]), .sum(sum[3]), .cout(carry[4]));
    full_adder fa4 (.a(x[4]), .b(y[4]), .cin(carry[4]), .sum(sum[4]), .cout(carry[5]));
    full_adder fa5 (.a(x[5]), .b(y[5]), .cin(carry[5]), .sum(sum[5]), .cout(carry[6]));
    full_adder fa6 (.a(x[6]), .b(y[6]), .cin(carry[6]), .sum(sum[6]), .cout(carry[7]));
    full_adder fa7 (.a(x[7]), .b(y[7]), .cin(carry[7]), .sum(sum[7]), .cout(carry[8]));
    full_adder fa8 (.a(x[8]), .b(y[8]), .cin(carry[8]), .sum(sum[8]), .cout(carry[9]));
    full_adder fa9 (.a(x[9]), .b(y[9]), .cin(carry[9]), .sum(sum[9]), .cout(carry[10]));

    assign cout = carry[10];
endmodule
