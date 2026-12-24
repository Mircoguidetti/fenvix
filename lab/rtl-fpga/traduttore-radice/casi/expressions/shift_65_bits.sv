// In 5.054 Verilator with its usual options gives 1 when a is negative, with -O0 all ones (which is also what IEEE 1800-2023 11.4.10 says)
module shift_65_bits(input clk, input signed [31:0] a, output reg [64:0] q);
  localparam FAR = -7;
  always @(posedge clk) {q} <= a >>> FAR;
endmodule
