module full_adder (
  input wire a, input wire b, input wire cin,
  output wire sum, output wire cout);

  // sum and carry equations
  assign sum  = a ^ b ^ cin;
  assign cout = (a & b) | (a & cin) | (b & cin);

endmodule