module top(input clk, input clk2, input [3:0] a, output logic [3:0] q, output logic [3:0] l);
 always_latch if (clk2) l = a + q; always_ff @(posedge clk) q <= l;
endmodule
