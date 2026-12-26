package p; function automatic int f(int x); return x+1; endfunction endpackage package q; function automatic int f(int x); return x+2; endfunction endpackage
module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
import p::*; function automatic int g(int x); import q::f; return f(x); endfunction assign y=g(a); assign r=a+2;

endmodule
