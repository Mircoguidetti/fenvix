// t - clk=2
module t(input clk, input [7:0] a, b, input s, output [8:0] y, output signed [8:0] z, output [15:0] m, output [7:0] ab); assign y = s ? a+b : a-b; assign z = $signed(a)-$signed(b); assign m = $signed({1'b0,a})*$signed(b); assign ab = $signed(a)<0 ? -a : a; endmodule
