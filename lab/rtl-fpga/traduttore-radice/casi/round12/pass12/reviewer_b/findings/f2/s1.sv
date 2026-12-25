module s1(input clk, input [7:0] a, b, input s, output [7:0] y, output reg [7:0] z, output [7:0] w);
 function [7:0] rev(input [7:0] p); integer j; begin rev = 0; for (j=0;j<8;j=j+1) rev[j] = p[7-j]; end endfunction
 assign y = rev(a); assign w = rev(b); always @(posedge clk) z <= a;
endmodule
