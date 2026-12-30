// old style: always @*, casex, integer, blocking temporaries in clocked processes, defparam, generate names, tasks with outputs
module fa(input a, b, c, output s, co); assign {co, s} = a + b + c; endmodule
module rca #(parameter W = 4) (input [W-1:0] a, b, input ci, output [W-1:0] s, output co); wire [W:0] c; assign c[0] = ci; assign co = c[W]; genvar i; generate for (i = 0; i < W; i = i + 1) begin : f fa u (.a(a[i]), .b(b[i]), .c(c[i]), .s(s[i]), .co(c[i+1])); end endgenerate endmodule
module g08 (input clk, rst, input [15:0] a, b, input [3:0] op, input ci, output reg [15:0] y, output reg [16:0] h, output co, output reg [4:0] lz, output reg pe, output [15:0] s);
  parameter ADD = 4'd0, XORR = 4'd1; reg [15:0] t; integer i, k; reg [7:0] hist [0:7]; reg [2:0] hp; wire [15:0] s2; defparam r.W = 16; rca r (a, b, ci, s, co);
  task absdiff; input [15:0] p, q; output [15:0] r; begin if (p > q) r = p - q; else r = q - p; end endtask
  function [4:0] clz; input [15:0] v; integer j; begin clz = 16; for (j = 0; j < 16; j = j + 1) if (v[j]) clz = 15 - j; end endfunction
  always @* begin casex (op) 4'b1xx0: lz = clz(a); 4'b01x1: lz = clz(b); default: lz = clz(a ^ b); endcase pe = 0; for (i = 0; i < 16; i = i + 1) pe = pe ^ a[i]; end
  always @(posedge clk) if (rst) begin y <= 0; hp <= 0; h <= 0; for (k = 0; k < 8; k = k + 1) hist[k] <= 0; end else begin
    t = a; case (op) ADD: t = a + b; XORR: t = a ^ b; 4'd2: absdiff(a, b, t); 4'd3: begin t[7:0] = b[15:8]; t = t << 1; end default: begin for (k = 0; k < 4; k = k + 1) if (op[k]) t = {t[14:0], t[15]}; end endcase
    y <= t; hist[hp] <= t[7:0]; hp <= hp + 1; h <= h - hist[hp] + t[7:0]; end
endmodule
