module t_s5(input clk, input signed [3:0] a, input signed [3:0] b, output reg signed [7:0] q); //CLK clk=2
always @(posedge clk) q <= a ** b; endmodule
