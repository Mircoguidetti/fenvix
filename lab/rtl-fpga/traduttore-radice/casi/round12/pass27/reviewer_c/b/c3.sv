module top(input clk, input clk2, input [3:0] a, input rst, output logic [3:0] y, output logic p);
 always_ff @(posedge clk) p <= $past(clk2); always_ff @(posedge clk) y <= $rose(clk2) ? a : y;
endmodule
