module top(input clk, input clk2, input s, input [3:0] a, output logic [3:0] q, output logic [3:0] p);
 logic en; always_latch if (!clk) en = s;
 wire g = clk & en; always_ff @(posedge g) q <= q + a;
 always_ff @(posedge clk2) p <= q ^ {4{g}};
endmodule
