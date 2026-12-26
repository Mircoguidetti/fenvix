module top(input clk, input clk2, input clk3, input [3:0] a, output logic [3:0] y, output logic [3:0] z);
 always_ff @(posedge clk iff clk2) y <= y + a; always_ff @(negedge clk2 iff clk3) z <= y;
endmodule
