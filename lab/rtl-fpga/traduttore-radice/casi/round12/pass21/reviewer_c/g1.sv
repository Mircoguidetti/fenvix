// narrow / same name in different scopes
package p1; localparam logic [7:0] N = 8'd200; endpackage
package p2; localparam logic [15:0] N = 16'd200; endpackage
module c #(parameter logic [15:0] P = 0)(output [15:0] o); assign o = P; endmodule
module ga(input clk, input [7:0] x, output [15:0] o); c #(.P(p1::N + p1::N)) u(o); endmodule
module gb(input clk, input [7:0] x, output [15:0] o); import p1::N; c #(.P(N + N)) u(o); endmodule
module gc(input clk, input [7:0] x, output [15:0] o); import p1::*; c #(.P(N + 8'd100)) u(o); endmodule
module gd(input clk, input [7:0] x, output [15:0] o); if (1) begin : g localparam logic [7:0] N = 200; c #(.P(N + N)) u(o); end endmodule
module ge #(parameter logic [7:0] N = 200)(input clk, input [7:0] x, output [15:0] o); if (1) begin : g localparam logic [15:0] N = 200; end c #(.P(N + N)) u(o); endmodule
module mid #(parameter logic [7:0] N = 1)(output [15:0] o); c #(.P(N + N)) u(o); endmodule
module gf(input clk, input [7:0] x, output [15:0] o); wire [15:0] a, b; mid #(.N(200)) u(a); mid #(.N(1)) v(b); assign o = a ^ b; endmodule
module gg(input clk, input [7:0] x, output [15:0] o); typedef logic [7:0] by; localparam by N = 200; c #(.P(N * 8'd2)) u(o); endmodule
module gh(input clk, input [7:0] x, output [15:0] o); localparam logic [7:0] N [2] = '{200, 100}; c #(.P(N[0] + N[1])) u(o); endmodule
module gi(input clk, input [7:0] x, output [15:0] o); localparam logic [7:0] N = 200; c #(.P(1 ? N + N : 0)) u(o); endmodule
module gj(input clk, input [7:0] x, output [15:0] o); localparam logic [7:0] N = 200; c #(.P($signed(N) + N)) u(o); endmodule
module gk(input clk, input [7:0] x, output [15:0] o); localparam logic [7:0] N = 200; c #(.P(N == 200 ? N + N : 8'd0)) u(o); endmodule
module gl(input clk, input [7:0] x, output [15:0] o); localparam logic [7:0] N = 200; c #(.P((N + N) >> 1)) u(o); endmodule
module gm(input clk, input [7:0] x, output [15:0] o); localparam logic [7:0] N = 200; c #(.P((N + N) / 8'd2)) u(o); endmodule
module w_ #(parameter W = 8, parameter logic [W-1:0] P = 0)(output [15:0] o); assign o = P; endmodule
module gn(input clk, input [7:0] x, output [15:0] o); localparam logic [7:0] N = 200; w_ #(.W(16), .P(N + N)) u(o); endmodule
module go(input clk, input [7:0] x, output [15:0] o); localparam logic [7:0] N = 200; w_ #(16, ~N) u(o); endmodule
typedef struct packed {logic [15:0] a; logic [15:0] b;} cfg_t;
module s_ #(parameter cfg_t P = 0)(output [15:0] o); assign o = P.a ^ P.b; endmodule
module gp(input clk, input [7:0] x, output [15:0] o); localparam logic [7:0] N = 200; s_ #(.P('{a: N + N, b: 0})) u(o); endmodule
module gq(input clk, input [7:0] x, output [15:0] o); localparam logic [7:0] N = 200; s_ #(.P({N + N, 16'd0})) u(o); endmodule
module gr(input clk, input [7:0] x, output [15:0] o); localparam logic [7:0] N = 200; c #(.P(16'(N + N))) u(o); endmodule
module gs(input clk, input [7:0] x, output [15:0] o); localparam logic [7:0] N = 200; localparam cfg_t C = '{a: N + N, b: 1}; assign o = C.a; endmodule
