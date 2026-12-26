module top(input clk, input clk2, input [3:0] a, output logic [3:0] y);
 always @(clk or clk2) y = y + a;
endmodule
