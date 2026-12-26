module s1(input clk, input [7:0] a, output logic [7:0] m, q);
  logic en = 0; always_latch if (!clk) en = 1'b0;
  wire g = clk & en; always_ff @(posedge g) q <= a;
  always_latch if (clk) m = a;
endmodule
