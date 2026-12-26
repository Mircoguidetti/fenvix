module top(input clk, input clk2, input [3:0] a, output logic [3:0] q, output logic [3:0] r);
 always_ff @(edge clk) q <= q + a;
 always_ff @(edge clk2 iff clk) r <= q;
endmodule
