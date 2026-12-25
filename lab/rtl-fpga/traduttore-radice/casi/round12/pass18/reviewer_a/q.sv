module t_f1(input clk, input [7:0] a, output [15:0] o); wire signed [31:0] k1 = 32'h80000000, k5 = 32'hffffffff; assign o = k5[k1 -: 18] + 3; endmodule
module t_f2(input clk, input [7:0] a, output [15:0] o); wire signed [31:0] k1 = 32'h80000000, k5 = 32'hffffffff; wire [31:0] k3 = 1; assign o = k3 + k5[k1 -: 18]; endmodule
module t_f3(input clk, input [7:0] a, output [15:0] o); wire signed [31:0] k1 = 32'd64, k5 = 32'hffffffff; wire [31:0] k3 = 1; assign o = k3 + k5[k1 -: 18]; endmodule
module t_f4(input clk, input [7:0] a, output [15:0] o); wire [2:0] k1 = 3; wire [31:0] k5 = 32'hffffffff; wire [31:0] k3 = 1; assign o = k3 + k5[k1 -: 8]; endmodule
module t_f5(input clk, input [7:0] a, output [15:0] o); wire [31:0] k1 = 33; wire [31:0] k5 = 32'hffffffff; wire [31:0] k3 = 1; assign o = k3 + k5[k1 +: 8]; endmodule
module t_f6(input clk, input [7:0] a, output [15:0] o); wire [31:0] k1 = 33; wire [31:0] k5 = 32'hffffffff; wire [31:0] k3 = 1; assign o = k3 + k5[k1]; endmodule
module t_f7(input clk, input [7:0] a, output [15:0] o); wire [5:0] k1 = 33; wire [31:0] k5 = 32'hffffffff; wire [31:0] k3 = 1; assign o = {k5[k1], k3[k1 +: 4]}; endmodule
module t_f8(input clk, input [7:0] a, output [15:0] o); wire [4:0] k1 = 28; wire [31:0] k5 = 32'hffffffff; wire [31:0] k3 = 1; assign o = k3 + k5[k1 +: 8]; endmodule
