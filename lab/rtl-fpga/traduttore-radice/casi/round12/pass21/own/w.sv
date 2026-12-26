module w0(input clk, input [31:0] a, input [1:0] i, output [15:0] o); logic [0:3][7:0] v; assign v = a; assign o = 8'(v[0:3] >>> i); endmodule
module w1(input clk, input [31:0] a, input [1:0] i, output [15:0] o); assign o = 8'(a[31:0] >> i); endmodule
module w2(input clk, input [31:0] a, input [1:0] i, output [15:0] o); assign o = 8'(a >> i); endmodule
module w3(input clk, input [31:0] a, input [1:0] i, output [15:0] o); logic [3:0][7:0] v; assign v = a; assign o = 8'(v[3:0] >> i); endmodule
module w4(input clk, input [31:0] a, input [1:0] i, output [15:0] o); logic [3:0][7:0] v; assign v = a; assign o = 8'(v[1:0] >> i); endmodule
module w5(input clk, input [31:0] a, input [1:0] i, output [15:0] o); logic [3:0][7:0] v; assign v = a; assign o = 8'(v >> i); endmodule
module w6(input clk, input [31:0] a, input [1:0] i, output [15:0] o); logic [3:0][7:0] v; assign v = a; assign o = 8'(v[1:0] / 16'd3); endmodule
module w7(input clk, input [31:0] a, input [1:0] i, output [15:0] o); logic [3:0][7:0] v; assign v = a; assign o = 8'((v[1:0] + 16'd3) >> i); endmodule
module w8(input clk, input [31:0] a, input [1:0] i, output [15:0] o); logic [3:0][7:0] v; assign v = a; assign o = 8'({v[1:0]} >> i); endmodule
module w9(input clk, input [31:0] a, input [1:0] i, output [15:0] o); logic [3:0][7:0] v; assign v = a; assign o = 8'(v[1:0] >> 3); endmodule
module wa(input clk, input [31:0] a, input [1:0] i, output [15:0] o); logic [3:0][7:0] v; assign v = a; assign o = 8'(v[a[0]] >> i); endmodule
module wb(input clk, input [31:0] a, input [1:0] i, output [15:0] o); logic [3:0][7:0] v; assign v = a; typedef logic [7:0] b_t; assign o = b_t'(v[1:0] >> i); endmodule
module wc(input clk, input [31:0] a, input [1:0] i, output [15:0] o); assign o = 8'(a[15:0] >> i); endmodule
module wd(input clk, input [31:0] a, input [1:0] i, output [15:0] o); assign o = 8'(a[8 +: 16] >> i); endmodule
module we(input clk, input [31:0] a, input [1:0] i, output [15:0] o); logic [3:0][7:0] v; assign v = a; assign o = 8'(v[1 +: 2] >> i); endmodule
module wf(input clk, input [31:0] a, input [1:0] i, output [15:0] o); logic [3:0][7:0] v; assign v = a; assign o = 4'(v[2] >> i); endmodule
