module e1(input clk, input [7:0] a, output [7:0] o); wire signed [2:0] c = 3; assign o = 1 - ((a[0] >> 32) / -(c[c])); endmodule
module e2(input clk, input [7:0] a, output [7:0] o); wire signed [2:0] c = 3; assign o = 1 - ((a[0] >> 32) / (c + 1)); endmodule
module e3(input clk, input [7:0] a, output [7:0] o); wire signed [2:0] c = 3; assign o = 1 - ((a[0] >> 32) / (c - 3)); endmodule
module e4(input clk, input [7:0] a, output [7:0] o); wire signed [2:0] c = 3; assign o = 1 - ((a & 0) / c); endmodule
module e5(input clk, input [7:0] a, output [7:0] o); wire signed [2:0] c = 0; assign o = 1 - ((a & 0) / c); endmodule
module e6(input clk, input [7:0] a, output [7:0] o); wire [2:0] c = 3; wire [2:0] d = 1; assign o = 1 - ((a & 0) / (c[d +: 1] ^ d)); endmodule
module e7(input clk, input [7:0] a, output [7:0] o); wire [2:0] c = 3; wire [2:0] d = 5; assign o = 1 - ((a & 0) % c[d]); endmodule
module e8(input clk, input [7:0] a, output [7:0] o); wire [2:0] c = 3; wire [2:0] d = 5; assign o = 1 - (c[d] / c[d]); endmodule
module e9(input clk, input [7:0] a, output [7:0] o); assign o = 1 - ((a & 0) / a); endmodule
