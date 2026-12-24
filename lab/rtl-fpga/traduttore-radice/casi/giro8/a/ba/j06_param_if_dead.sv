module j06_param_if_dead #(parameter W = 4)(input clk, input [W-1:0] x, output reg [7:0] q); always @(posedge clk) if (W == 8) q <= x[7:4]; else q <= x; endmodule
