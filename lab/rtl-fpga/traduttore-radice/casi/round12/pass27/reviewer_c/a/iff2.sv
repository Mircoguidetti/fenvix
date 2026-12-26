module top(input clk, input clk2, input [3:0] a, output logic [3:0] q);
 always_ff @(posedge clk iff !clk2) q <= q + a;
endmodule
