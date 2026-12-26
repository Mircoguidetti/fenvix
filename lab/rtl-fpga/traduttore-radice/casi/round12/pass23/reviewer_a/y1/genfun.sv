//# genfun
module t(input clk, input [15:0] a, output [15:0] o, p); genvar i; generate for (i=0;i<4;i=i+1) begin: g localparam S = i * 2 + 1; function [3:0] f(input [3:0] x); f = (x << i) ^ S ^ (x >> (4 - i)); endfunction localparam [3:0] Q = f(9); assign o[i*4 +: 4] = f(a[i*4 +: 4]); assign p[i*4 +: 4] = Q ^ a[3:0]; end endgenerate endmodule
