module a1(input clk, input [4:0] v0, input [2:0] m, output o); wire [2:4] v1; assign v1 = 65'd91; wire signed [2:0] n1 = 2; assign o = v1[4 +: 2] < v0[n1]; endmodule
module a2(input clk, input [4:0] v0, input [2:0] m, output o); wire [2:4] v1; assign v1 = 65'd91; assign o = v1[4 +: 2] < v0[2]; endmodule
module a3(input clk, input [4:0] v0, input [2:0] m, output o); wire [2:4] v1; assign v1 = 65'd91; assign o = v1[4 +: 2] < v0[m]; endmodule
module a4(input clk, input [4:0] v0, input [2:0] m, output o); wire [2:4] v1; assign v1 = 65'd91; wire [2:0] n1 = 2; assign o = v1[4 +: 2] < v0[n1]; endmodule
module a5(input clk, input [4:0] v0, input [2:0] m, output o); wire [2:4] v1; assign v1 = 65'd91; wire signed [2:0] n1 = 2; assign o = v1[4 +: 2] < v0[n1 +: 2]; endmodule
module a6(input clk, input [4:0] v0, input [2:0] m, output o); wire [2:4] v1; assign v1 = v0; wire signed [2:0] n1 = 2; assign o = v1[4 +: 2] < v0[n1]; endmodule
module a7(input clk, input [4:0] v0, input [2:0] m, output o); wire [2:4] v1; assign v1 = 65'd91; wire signed [2:0] n1 = 2; assign o = v1[4 +: 2] < (v0 >> n1); endmodule
module a8(input clk, input [4:0] v0, input [2:0] m, output o); wire [2:4] v1; assign v1 = 65'd91; wire signed [2:0] n1 = 2; assign o = v1[4 +: 2] < v0[n1 + m[0]]; endmodule
module a9(input clk, input [4:0] v0, input [2:0] m, output o); wire [2:4] v1; assign v1 = 65'd91; wire n1 = 1; assign o = v1[4 +: 2] < (v0 & {5{n1}}); endmodule
module b1(input clk, input [4:0] v0, input [2:0] m, output o); wire [2:4] v1; assign v1 = 65'd91; wire n1 = 1; assign o = v1[4 +: 2] < (n1 ? v0 : m); endmodule
module b2(input clk, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; wire signed [2:0] n1 = 2; assign o = v1[4 +: 2] + v0[n1]; endmodule
module b3(input clk, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; wire signed [2:0] n1 = 2; assign o = 2'bxx + v0[n1]; endmodule
module b4(input clk, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; wire [4:0] w = 0; assign o = v1[4 +: 2] + v0[w[4 -: 2]]; endmodule
