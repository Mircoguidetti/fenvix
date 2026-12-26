module q8(input clk, input [4:0] b, output reg [7:0] y);
 function [4:0] g(input [4:0] b);
 integer i;
 for (i=0;i<5;i=i+1) g[i]=b[4-i];
 endfunction function [4:0] f(input [4:0] b);
 f = g(b) + 1;
 endfunction always @(posedge clk) y <= f(b);
 endmodule
