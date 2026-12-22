// top level carry save adder (name matches the testbench)
module csa_adder3 (input wire [7:0] a, input wire [7:0] b, input wire [7:0] c,
                          output wire [9:0] cs_sum, output wire [9:0] cs_carry,
                          output wire [9:0] result);

  wire [7:0] sum_bits;
  wire [7:0] carry_bits;
  wire       unused_cout;

  csa_8 compress (.a(a), .b(b), .c(c), .sum_bits(sum_bits), .carry_bits(carry_bits));

  // carry vector shifted left by 1
  assign cs_sum   = {2'b00, sum_bits};
  assign cs_carry = {1'b0, carry_bits, 1'b0};

  rca10 final_cpa (.x(cs_sum), .y(cs_carry), .cin(1'b0), .sum(result), .cout(unused_cout));
endmodule       