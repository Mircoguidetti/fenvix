// t - clk=2
module t(input clk, input [1:0] op, input [7:0] a, b, output [7:0] y); wire [7:0] w; function [8:0] add; input [7:0] p,q; input c; add=p+q+c; endfunction function [7:0] sat(input [8:0] x); if(x[8]) sat=8'hff; else sat=x[7:0]; endfunction assign w=op[0]?~b:b; assign y=sat(add(a,w,op[1])); endmodule
