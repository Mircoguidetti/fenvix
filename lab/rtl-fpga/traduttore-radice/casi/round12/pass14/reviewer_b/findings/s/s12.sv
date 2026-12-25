module t_s12(input clk, input [3:0] v, input [7:0] d, output reg [7:0] q); //CLK clk=2
always @(posedge v) q <= d; endmodule
