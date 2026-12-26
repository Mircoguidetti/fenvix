module q1(input clk, input [4:0] b, output reg [4:0] y);
 function [4:0] f(input [4:0] b);
 integer i;
 for (i=0;i<5;i=i+1) f[i]=^(b>>i);
 endfunction always @(posedge clk) y <= f(b);
 endmodule
