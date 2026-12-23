module q(input clk, input rst, input en, input a, input [2:0] i, input [3:0] d, output [3:0] y);
 reg [3:0] r;
 initial r = 9; always @(posedge clk iff en) r <= d;
 assign y = r;
endmodule
