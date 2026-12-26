module top(input clk, input clk2, input [3:0] a, output logic [3:0] y, output logic l);
 always_latch if (clk) l = clk2; always_ff @(negedge clk iff l) y <= y + a;
endmodule
