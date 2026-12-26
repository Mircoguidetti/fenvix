module q7(input clk, input [36:0] b, output reg [39:0] y, output reg z);
 function [36:0] f(input [36:0] b);
 integer i;
 for (i=0;i<37;i=i+1) f[i]=b[36-i];
 endfunction always @(posedge clk) begin y <= f(b)+1;
 z <= ^f(b);
 end endmodule
