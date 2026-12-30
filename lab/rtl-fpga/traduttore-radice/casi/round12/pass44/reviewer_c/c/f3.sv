// Verilog-2001 DSP team style: defparam-free macros, integer loops, signed regs, Booth multiplier, saturating accumulators, FIR, CORDIC
`timescale 1ns/1ps
`define SAT(x, hi, lo) (((x) > (hi)) ? (hi) : ((x) < (lo)) ? (lo) : (x))
module booth (a, b, p); parameter W = 8; input signed [W-1:0] a, b; output reg signed [2*W-1:0] p; reg [2:0] sel; reg signed [2*W-1:0] pp; integer i;
  always @(a or b) begin p = 0; for (i = 0; i < W/2; i = i + 1) begin sel = (i == 0) ? {b[1:0], 1'b0} : {b[2*i+1], b[2*i], b[2*i-1]};
     case (sel) 3'b001, 3'b010: pp = a; 3'b011: pp = a <<< 1; 3'b100: pp = -(a <<< 1); 3'b101, 3'b110: pp = -a; default: pp = 0; endcase
     p = p + (pp <<< (2*i)); end end endmodule
module cordic (clk, x0, y0, z0, x, y, z); parameter W = 12, N = 6; input clk; input signed [W-1:0] x0, y0, z0; output signed [W-1:0] x, y, z;
  reg signed [W+1:0] xr [0:N], yr [0:N]; reg signed [W-1:0] zr [0:N]; 
  function [W-1:0] atan; input integer k; case (k) 0: atan = 12'd512; 1: atan = 12'd302; 2: atan = 12'd160; 3: atan = 12'd81; 4: atan = 12'd41; 5: atan = 12'd20; default: atan = 12'd10; endcase endfunction
  always @* begin xr[0] = x0; yr[0] = y0; zr[0] = z0; end
  genvar k; generate for (k = 0; k < N; k = k + 1) begin : st wire neg = zr[k][W-1]; always @(posedge clk) begin xr[k+1] <= neg ? xr[k] + (yr[k] >>> k) : xr[k] - (yr[k] >>> k); yr[k+1] <= neg ? yr[k] - (xr[k] >>> k) : yr[k] + (xr[k] >>> k); zr[k+1] <= neg ? zr[k] + $signed(atan(k)) : zr[k] - $signed(atan(k)); end end endgenerate
  assign x = `SAT(xr[N], 14'sd2047, -14'sd2048); assign y = `SAT(yr[N], 14'sd2047, -14'sd2048); assign z = zr[N]; endmodule
module f3 (clk, rst, en, din, cw, ca, cd, dout, x0, y0, z0, x, y, z, ovf); parameter T = 5; input clk, rst, en; input signed [7:0] din; input cw; input [2:0] ca; input signed [7:0] cd; output reg signed [15:0] dout; input signed [11:0] x0, y0, z0; output signed [11:0] x, y, z; output reg ovf;
  reg signed [7:0] c [0:T-1]; reg signed [7:0] d [0:T-1]; reg signed [19:0] acc; wire signed [15:0] pr [0:T-1]; integer i;
  genvar g; generate for (g = 0; g < T; g = g + 1) begin : tap booth #(.W(8)) m (.a(d[g]), .b(c[g]), .p(pr[g])); end endgenerate
  always @(posedge clk) if (cw && ca < T) c[ca] <= cd;
  always @(posedge clk) if (rst) for (i = 0; i < T; i = i + 1) d[i] <= 8'sd0; else if (en) begin d[0] <= din; for (i = 1; i < T; i = i + 1) d[i] <= d[i-1]; end
  always @* begin acc = 20'sd64; for (i = 0; i < T; i = i + 1) acc = acc + pr[i]; end
  always @(posedge clk) if (rst) begin dout <= 0; ovf <= 1'b0; end else begin dout <= `SAT(acc >>> 7, 20'sd255, -20'sd256); ovf <= ovf | (acc >>> 7) != $signed(acc[15:7]); end
  cordic cc (clk, x0, y0, z0, x, y, z);
endmodule
