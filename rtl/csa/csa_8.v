// 8 bit carry s ave stage
module csa_8 (input wire [7:0] a, input wire [7:0] b, input wire [7:0] c,
              output wire [7:0] sum_bits, output wire [7:0] carry_bits);

  full_adder fa0 (.a(a[0]), .b(b[0]), .cin(c[0]), .sum(sum_bits[0]), .cout(carry_bits[0]));
  full_adder fa1 (.a(a[1]), .b(b[1]), .cin(c[1]), .sum(sum_bits[1]), .cout(carry_bits[1]));
  full_adder fa2 (.a(a[2]), .b(b[2]), .cin(c[2]), .sum(sum_bits[2]), .cout(carry_bits[2]));
  full_adder fa3 (.a(a[3]), .b(b[3]), .cin(c[3]), .sum(sum_bits[3]), .cout(carry_bits[3]));
  full_adder fa4 (.a(a[4]), .b(b[4]), .cin(c[4]), .sum(sum_bits[4]), .cout(carry_bits[4]));
  full_adder fa5 (.a(a[5]), .b(b[5]), .cin(c[5]), .sum(sum_bits[5]), .cout(carry_bits[5]));
  full_adder fa6 (.a(a[6]), .b(b[6]), .cin(c[6]), .sum(sum_bits[6]), .cout(carry_bits[6]));
  full_adder fa7 (.a(a[7]), .b(b[7]), .cin(c[7]), .sum(sum_bits[7]), .cout(carry_bits[7]));
endmodule