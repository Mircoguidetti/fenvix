//// winside 
module winside(input clk, input [7:0] a, b, output reg [3:0] o, output w, x, y); assign w = a inside {[8'h10:8'h1f], 8'h33, 8'b1?0?_1111}; assign x = a ==? 8'b1??0_0?1?; assign y = a !=? {b[7:4], 4'b1?0?}; always @(posedge clk) case (a) inside [0:9]: o <= 1; 8'b1???_0000: o <= 2; 12, 14: o <= 3; [100:$]: o <= 4; default: o <= 5; endcase endmodule
//// uniqif 
module uniqif(input clk, input [3:0] a, output reg [2:0] o); always_ff @(posedge clk) begin unique if (a[0]) o <= 1; else if (a[1]) o <= 2; else priority if (a[2]) o <= 3; else if (a[3]) o <= 4; unique0 case (a) 1: o <= 5; 2: o <= 6; endcase end endmodule
//// union1 
module union1(input clk, input [31:0] d, input s, output reg [31:0] q, output [7:0] b, output v); typedef struct packed {logic [6:0] f7; logic [4:0] rs2, rs1; logic [2:0] f3; logic [4:0] rd; logic [6:0] op;} r_t; typedef struct packed {logic [11:0] imm; logic [4:0] rs1; logic [2:0] f3; logic [4:0] rd; logic [6:0] op;} i_t; typedef union packed {logic [31:0] raw; r_t r; i_t i; logic [3:0][7:0] by;} u_t; u_t u; always @(posedge clk) begin u.raw <= d; if (s) begin u.r.rd <= u.i.rs1; u.by[3] <= 8'h1; end q <= {u.i.imm, 8'(u.r.f7), u.r.rs2, u.by[0]}; end assign b = u.by[d[1:0]]; assign v = u.r == u.i; endmodule
//// defp 
module defp_s(input clk, input [7:0] d, output reg [7:0] q); parameter K = 1; parameter MODE = "SLOW"; generate if (MODE == "FAST") begin : g always @(posedge clk) q <= d + K; end else begin : g always @(negedge clk) q <= d ^ K; end endgenerate endmodule
module defp(input clk, input [7:0] d, output [7:0] a, b, c); defp_s u0(clk, d, a); defparam u0.K = 5; defp_s #(.MODE("FAST")) u1(clk, d, b); defp_s #(9, "FAST") u2(clk, a, c); endmodule
//// hier1 
module hier1_s(input clk, input [7:0] d); reg [7:0] cnt; reg [3:0] m [0:3]; always @(posedge clk) begin cnt <= cnt + d; m[d[1:0]] <= d[7:4]; end endmodule
module hier1(input clk, input [7:0] d, input w, output [7:0] o, output reg [3:0] p); hier1_s u(clk, d); assign o = u.cnt ^ u.m[2]; always @(posedge clk) begin p <= u.m[d[3:2]]; end endmodule
//// hierw 
module hierw_s(input clk, input [7:0] d); reg [7:0] cnt; reg mode; always @(posedge clk) if (mode) cnt <= cnt + d; endmodule
module hierw(input clk, input [7:0] d, input w, output [7:0] o); hierw_s u(clk, d); always @(posedge clk) u.mode <= w; assign o = u.cnt; endmodule
//// dly 
`timescale 1ns/1ps
module dly(input clk, input rst, input [3:0] d, output reg [3:0] q, output [3:0] z); parameter TCQ = 1; always @(posedge clk) if (rst) q <= #TCQ 0; else q <= #1 q + d; assign #2 z = q ^ d; endmodule
//// wands 
module wands(input a, b, c, output o, p, q, r); wand x; assign x = a; assign x = b; wor y; assign y = b; assign y = c; supply1 vdd; supply0 gnd; assign o = x; assign p = y; assign q = vdd & a; assign r = gnd | b; endmodule
//// tribus 
module tribus(input [2:0] en, input [7:0] a, b, c, output [7:0] o); wire [7:0] bus; assign bus = en[0] ? a : 8'hzz; assign bus = (en[1] & ~en[0]) ? b : 8'hzz; assign bus = (en[2] & ~|en[1:0]) ? c : 8'hzz; assign o = bus; endmodule
//// arrport 
module arrport_s(input clk, input [3:0] d, output reg [3:0] q); always @(posedge clk) q <= d; endmodule
module arrport(input clk, input [15:0] d, input [1:0] k, output [3:0] o, output [15:0] p); wire [3:0] m [0:3]; genvar i; generate for (i=0;i<4;i=i+1) arrport_s u(.clk(clk), .d(d[4*i+:4]), .q(m[i])); endgenerate assign o = m[k]; arrport_s v[3:0](clk, d, p); endmodule
//// widemul 
module widemul(input clk, input signed [63:0] a, b, input [95:0] c, output reg signed [127:0] p, output reg [95:0] q, r, output reg [159:0] s); always @(posedge clk) begin p <= a * b; q <= c / {b[31:0], a[15:0]}; r <= c % 96'(a); s <= c * c; end endmodule
//// sgnmix 
module sgnmix(input clk, input signed [7:0] a, input [7:0] b, input signed [3:0] c, output reg signed [15:0] o, p, q, output reg l, m, n); always @(posedge clk) begin o <= a * c; p <= a * b; q <= (a + c) >>> 1; l <= a < c; m <= a < b; n <= -a > c; if (a[7]) o <= a / c; if (b[0]) p <= {a} >>> 2; end endmodule
//// ifacem 
interface ifacem_if #(parameter W = 8) (input logic clk); logic v, r; logic [W-1:0] d; modport m(output v, d, input r); modport s(input v, d, output r); function automatic logic fire(); return v & r; endfunction endinterface
module ifacem_p(ifacem_if.m i, input logic go, input logic [7:0] x); always_ff @(posedge i.clk) if (!i.v || i.r) begin i.v <= go; i.d <= x; end endmodule
module ifacem_c(ifacem_if.s i, input logic st, output logic [7:0] y); assign i.r = !st; always_ff @(posedge i.clk) if (i.fire()) y <= i.d; endmodule
module ifacem(input logic clk, go, st, input logic [7:0] x, output logic [7:0] y); ifacem_if #(8) b(clk); ifacem_p p(b, go, x); ifacem_c c(.i(b), .st, .y); endmodule
//// casexz 
module casexz(input clk, input [5:0] a, output reg [3:0] o, output reg [3:0] p); always @(posedge clk) begin casex (a) 6'b1xx0zz: o <= 1; 6'bx1x1x1: o <= 2; 6'b000???: o <= 3; default: o <= 4; endcase case (1'b1) a[0]: p <= 1; a[1] & a[2]: p <= 2; a[3]: p <= 3; default: p <= 0; endcase end endmodule
