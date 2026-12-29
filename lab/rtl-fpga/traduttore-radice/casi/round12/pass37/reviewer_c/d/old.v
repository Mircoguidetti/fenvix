`define W 16
`timescale 1ns/1ps
module alu_old(clk, rst, op, a, b, cin, y, c, v, z, n);
 parameter W = `W; parameter ADD=3'd0, SUB=3'd1, ANDD=3'd2, SLT=3'd3, SRA=3'd4, ROL=3'd5, MULH=3'd6;
 input clk, rst; input [2:0] op; input [W-1:0] a, b; input cin; output [W-1:0] y; output c, v, z, n; reg [W-1:0] y; reg c, v; wire signed [W-1:0] sa = a; wire signed [W-1:0] sb = b; reg [W-1:0] t; reg tc, tv; reg [2*W-1:0] m; integer k;
 task addsub; input [W-1:0] x, w; input ci; output [W-1:0] r; output co, ov; begin {co, r} = {1'b0,x} + {1'b0,w} + ci; ov = (x[W-1]==w[W-1]) && (r[W-1]!=x[W-1]); end endtask
 always @(op or a or b or cin or sa or sb) begin t = {W{1'b0}}; tc = 0; tv = 0; m = 0;
  casex (op) ADD: addsub(a,b,cin,t,tc,tv); SUB: addsub(a,~b,1'b1,t,tc,tv); ANDD: t = a & b; SLT: t = sa < sb; SRA: t = sa >>> b[3:0]; ROL: begin t = a; for (k=0;k<W;k=k+1) if (k < b[3:0]) t = {t[W-2:0], t[W-1]}; end 3'b11?: begin m = sa*sb; t = m[2*W-1:W]; end endcase end
 always @(posedge clk or posedge rst) if (rst) begin y <= #1 0; c <= #1 0; v <= #1 0; end else begin y <= #1 t; {c, v} <= #1 {tc, tv}; end
 assign z = ~|y, n = y[W-1];
endmodule
module bank(clk, we, wa, wd, ra, rd); parameter AW=4, DW=8, INIT=0; input clk, we; input [AW-1:0] wa, ra; input [DW-1:0] wd; output reg [DW-1:0] rd; reg [DW-1:0] mem[0:(1<<AW)-1]; integer i; initial begin for (i=0;i<(1<<AW);i=i+1) mem[i]=INIT+i; rd = 0; end
 always @(posedge clk) begin if (we) mem[wa] <= wd; rd <= (we && wa==ra) ? wd : mem[ra]; end endmodule
module old(clk, rst, op, a, b, cin, y, f, we, ra, wa, rd);
 input clk, rst, cin, we; input [2:0] op; input [15:0] a, b; output [15:0] y; output [3:0] f; input [3:0] ra, wa; output [15:0] rd; alu_old #(.W(16)) u0(clk, rst, op, a, b, cin, y, f[3], f[2], f[1], f[0]); bank u1(.clk(clk), .we(we), .wa(wa), .wd(y[7:0]), .ra(ra), .rd(rd[7:0])); bank u2(.clk(clk), .we(we), .wa(wa), .wd(y[15:8]), .ra(ra), .rd(rd[15:8])); defparam u2.INIT = 8'h30;
endmodule
