module top(input clk, input [3:0] a, output logic [3:0] y, output logic [3:0] z);
 always_ff @(posedge clk iff clk) y <= y + a; always_ff @(edge clk iff !clk) z <= z + 1;
endmodule
