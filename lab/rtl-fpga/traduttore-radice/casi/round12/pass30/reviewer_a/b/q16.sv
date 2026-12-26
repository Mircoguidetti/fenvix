module q16(input clk, input [70:0] b, output reg [79:0] y, output reg z);
 function [70:0] f(input [70:0] b);
 integer i;
 for (i=0;i<71;i=i+1) f[i]=b[70-i];
 endfunction always @(posedge clk) begin y <= f(b)+1;
 z <= f(b) > 71'd12345;
 end endmodule
