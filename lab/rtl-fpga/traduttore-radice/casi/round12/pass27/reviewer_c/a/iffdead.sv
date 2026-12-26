module top(input clk, input [3:0] a, output logic [3:0] q);
 logic [3:0] c; always_ff @(posedge clk) c <= c + 1;
 wire t = c == 3; logic u; always_latch if (!clk) u = t;
 always_ff @(posedge clk iff u) q <= q + a;
endmodule
