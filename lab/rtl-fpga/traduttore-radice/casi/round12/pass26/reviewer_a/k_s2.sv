module s2(input clk, input [7:0] a, output logic [7:0] m, q, output logic r);
  logic en = 0; always_latch if (!clk) en = 1'b0;
  wire g = clk & en; always_ff @(posedge g) q <= a;
  always_latch if (clk) m = a;
  always_latch if (!clk) r = m[0];
endmodule
