//# h
module t(input clk, input [7:0] a, output [31:0] o); function [7:0] rev(input [7:0] x); integer i; for (i=0;i<8;i=i+1) rev[7-i] = x[i]; endfunction assign o = {rev(a), rev(rev(a)+1), {4{a[0]}}, ~|a, ^~a, 2'b01} >> (a[2:0] * 2); endmodule
