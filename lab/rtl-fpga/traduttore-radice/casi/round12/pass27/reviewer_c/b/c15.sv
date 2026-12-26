module top(input clk, input clk2, input [3:0] a, output logic [3:0] y);
 always_ff @(posedge (clk & clk2)) y <= y + a;
endmodule
