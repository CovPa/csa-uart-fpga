`timescale 1ns / 1ps

module tb_carry_save_adder8;
// Testbench inputs
reg [7:0] a, b, c;
// Outputs from the carry save adder
wire [9:0] cs_sum;
wire [9:0] cs_carry;
wire [9:0] result;
// Expected result and test counters
reg [9:0] expected;
integer i;
integer pass_count;
integer fail_count;
// Connect testbench to the design
csa_adder3 uut (
.a(a),
.b(b),
.c(c),
.cs_sum(cs_sum),
.cs_carry(cs_carry),
.result(result)
);
// Task to test different input values
task check_result;
input [7:0] test_a;
input [7:0] test_b;
input [7:0] test_c;
begin
a = test_a;
b = test_b;
c = test_c;
// Allow outputs to settle (5 ns x 110 tests = 550 ns, inside Vivado's default 1000 ns run)
#5;
// Calculate expected result
expected = {2'b00, a} + {2'b00, b} + {2'b00, c};
// Compare actual and expected results
if ((result === expected) &&
((cs_sum + cs_carry) === expected)) begin
$display("PASS: A=%d B=%d C=%d Result=%d",
a, b, c, result);
pass_count = pass_count + 1;
end
else begin
$display("FAIL: A=%d B=%d C=%d Expected=%d Got=%d",
a, b, c, expected, result);
fail_count = fail_count + 1;
end
end
endtask
// Main simulation
initial begin
pass_count = 0;
fail_count = 0;
$display("8-BIT CARRY SAVE ADDER TESTBENCH");
$display("--------------------------------");
// Directed corner case tests
check_result(0, 0, 0);
check_result(255, 255, 255);
check_result(255, 0, 0);
check_result(0, 255, 0);
check_result(0, 0, 255);
check_result(1, 1, 1);
check_result(255, 255, 0);
check_result(128, 128, 128);
check_result(85, 170, 255);
check_result(15, 15, 15);
// Random test cases
$display("--------------------------------");
$display("STARTING RANDOM TESTS");
for (i = 0; i < 100; i = i + 1) begin
check_result($random, $random, $random);
end
// Final simulation summary
$display("--------------------------------");
$display("SIMULATION COMPLETE");
$display("Passed Tests = %0d", pass_count);
$display("Failed Tests = %0d", fail_count);
if (fail_count == 0)
$display("ALL TESTS PASSED");
else
$display("SOME TESTS FAILED");
$finish;
end
endmodule