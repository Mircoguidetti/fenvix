// verilog-95: tasks on globals, named blocks with disable, casex, defparam, primitives, hierarchical names
`timescale 1ns/1ps
`define W 8
primitive mux_p(o, s, a, b); output o; input s, a, b; table 0 1 ? : 1; 0 0 ? : 0; 1 ? 1 : 1; 1 ? 0 : 0; ? 1 1 : 1; ? 0 0 : 0; endtable endprimitive
module cell_ff(q, d, c, r); parameter INIT = 1'b0; output q; reg q; input d, c, r; always @(posedge c or posedge r) if (r) q <= #1 INIT; else q <= #1 d; endmodule
module t1(clk, rst, op, a, b, y, z, flg, pe, m, tri_o);
 input clk, rst; input [3:0] op; input [`W-1:0] a, b; output [`W-1:0] y; reg [`W-1:0] y; output reg [`W:0] z; output flg; output reg [2:0] pe; output [3:0] m; output [7:0] tri_o;
 reg [`W-1:0] acc; reg c; integer i; supply0 gnd; supply1 vdd; wire n1, n2, n3; tri [7:0] bus; assign bus = op[0] ? a : 8'bz; assign bus = op[0] ? 8'bz : b; assign tri_o = bus;
 nand (n1, a[0], b[0]); xor x1(n2, a[1], b[1], n1); bufif1 (n3, n2, vdd); assign flg = n3 | gnd;
 mux_p u[3:0] (m, op[1], a[3:0], b[3:0]);
 task alu; input [3:0] o; begin casex (o) 4'b1xxx: {c, y} = a + b + c; 4'b01x0: {c, y} = a - b; 4'b01x1: begin y = a >>> 1; c = a[0]; end 4'b0010: y = {a[0], a[7:1]}; 4'b000x: y = o[0] ? ~a : a ^ b; default: y = acc; endcase end endtask
 always @(op or a or b or acc) begin c = op[3] & acc[0]; alu(op); z = {c, y}; end
 always @(a) begin : enc pe = 0; for (i = 7; i >= 0; i = i - 1) if (a[i]) begin pe = i; disable enc; end end
 always @(posedge clk) if (rst) acc <= 0; else acc <= y;
 wire q; defparam ff.INIT = 1'b1; cell_ff ff(q, ff2.q, clk, rst); cell_ff ff2(, q ^ a[0], clk, rst); specify (clk => flg) = (1, 2); endspecify
endmodule
