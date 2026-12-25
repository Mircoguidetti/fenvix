module t_s8(input clk, input [7:0] d, input [3:0] i, output reg [7:0] q); //CLK clk=2
always @(posedge clk) q[i] <= d[i]; endmodule
