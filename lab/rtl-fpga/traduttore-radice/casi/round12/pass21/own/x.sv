module x0(input clk, input [31:0] a, input [1:0] i, output [15:0] o); logic [3:0][7:0] v; assign v = a; assign o = v[0] >> i; endmodule
module x1(input clk, input [31:0] a, input [1:0] i, output [7:0] o); logic [3:0][7:0] v; assign v = a; assign o = v >> i; endmodule
module x2(input clk, input [31:0] a, input [1:0] i, output [7:0] o); struct packed {logic [15:0] h, l;} v; assign v = a; assign o = 8'(v >> i); endmodule
module x3(input clk, input [31:0] a, input [1:0] i, output o); logic [3:0][7:0] v; assign v = a; assign o = (v >> i) == 8'h3; endmodule
module x4(input clk, input [31:0] a, input [1:0] i, output [7:0] o); logic [3:0][7:0] v; assign v = a; assign o = 8'(v / 3); endmodule
module x5(input clk, input [31:0] a, input [1:0] i, output [7:0] o); logic [3:0][7:0] v; assign v = a; assign o = 8'(i[0] ? v >> i : v); endmodule
module x6(input clk, input [31:0] a, input [1:0] i, output [7:0] o); logic [3:0][7:0] v; assign v = a; assign o = 8'(v / v[1]); endmodule
module x7(input clk, input [31:0] a, input [1:0] i, output o); logic [3:0][7:0] v; assign v = a; assign o = 1'(v == 32'h3); endmodule
module x8(input clk, input [31:0] a, input [1:0] i, output o); logic [3:0][7:0] v; assign v = a; assign o = 1'(!v); endmodule
module x9(input clk, input [31:0] a, input [1:0] i, output [7:0] o); logic [3:0][7:0] v; assign v = a; assign o = 8'((v + 1) >> i); endmodule
module xa(input clk, input [31:0] a, input [1:0] i, output [7:0] o); logic [3:0][7:0] v; assign v = a; assign o = 8'((v & v) >> i); endmodule
module xb(input clk, input [31:0] a, input [1:0] i, output [7:0] o); logic signed [3:0][7:0] v; assign v = a; assign o = 8'(v >>> i); endmodule
module xc(input clk, input [31:0] a, input [1:0] i, output [7:0] o); typedef enum logic [31:0] {A, B} e_t; e_t v; assign v = e_t'(a); assign o = 8'(v >> i); endmodule
module xd(input clk, input [31:0] a, input [1:0] i, output [7:0] o); typedef logic [31:0] e_t; e_t v; assign v = e_t'(a); assign o = 8'(v >> i); endmodule
module xe(input clk, input [31:0] a, input [1:0] i, output [7:0] o); logic [3:0][7:0] v; assign v = a; assign o = 8'(v % 7); endmodule
module xf(input clk, input [31:0] a, input [1:0] i, output [7:0] o); logic [3:0][7:0] v; assign v = a; function [7:0] f(input [7:0] x); f = x; endfunction assign o = f(v >> i); endmodule
module xg(input clk, input [31:0] a, input [1:0] i, output [7:0] o); logic [3:0][7:0] v; assign v = a; assign o = {8'(v >> i)}; endmodule
module xh(input clk, input [31:0] a, input [1:0] i, output [7:0] o); logic [3:0][7:0] v; assign v = a; typedef logic [7:0] b; assign o = b'(v >> i); endmodule
module xi(input clk, input [31:0] a, input [1:0] i, output [7:0] o); logic [3:0][7:0] v; assign v = a; assign o = 8'(v >> 8); endmodule
module xk(input clk, input [31:0] a, input [1:0] i, output [7:0] o); localparam logic [3:0][7:0] V = 32'hdeadbeef; localparam logic [7:0] C = 8'(V >> 4); assign o = C ^ a; endmodule
module xl(input clk, input [31:0] a, input [1:0] i, output [7:0] o); logic [3:0][7:0] v; assign v = a; assign o = 8'(v[3:2]) >> i; endmodule
module xm(input clk, input [31:0] a, input [1:0] i, output [7:0] o); logic [31:0] v; assign v = a; assign o = v[7:0] >> i; endmodule
module xn(input clk, input [31:0] a, input [1:0] i, output [7:0] o); logic [3:0][7:0] v; assign v = a; assign o = 8'(v) >> i; endmodule
