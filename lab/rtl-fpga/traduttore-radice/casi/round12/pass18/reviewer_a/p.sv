module t_e1(input clk, input [7:0] a, output [15:0] o); wire signed [31:0] k1 = 32'h80000000, k5 = 32'hffffffff; assign o = k5[k1 -: 18]; endmodule
module t_e2(input clk, input [7:0] a, output [15:0] o); wire [31:0] k3 = 32'hffffffff; wire signed [31:0] k5 = 32'hffffffff; assign o = k3 << k5; endmodule
module t_e3(input clk, input [7:0] a, output [15:0] o); wire signed [31:0] k1 = 40, k5 = 32'hffffffff; assign o = k5[k1 -: 8]; endmodule
module t_e4(input clk, input [7:0] a, output [15:0] o); wire signed [31:0] k1 = 47, k5 = 32'hffffffff; assign o = k5[k1 +: 8]; endmodule
module t_e5(input clk, input [7:0] a, output [15:0] o); wire [5:0] k1 = 40; wire [31:0] k5 = 32'hffffffff; assign o = k5[k1 +: 8] ; endmodule
module t_e6(input clk, input [7:0] a, output [15:0] o); wire [5:0] k1 = 40; wire [31:0] k5 = 32'hffffffff; assign o = k5[k1] ; endmodule
module t_e7(input clk, input [7:0] a, output [15:0] o); wire [2:0] k1 = 3; wire [31:0] k5 = 32'hffffffff; assign o = k5[k1 -: 8] ; endmodule
module t_e8(input clk, input [7:0] a, output [15:0] o); wire [2:0] k1 = 3; wire [31:0] k5 = 32'hffffffff; assign o = k5[k1 -: 8] + a; endmodule
