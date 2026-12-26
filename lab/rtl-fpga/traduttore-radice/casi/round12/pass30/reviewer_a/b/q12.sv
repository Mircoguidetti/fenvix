module q12(input clk, input [4:0] b, input s, output reg [7:0] y);
 function [4:0] g(input [4:0] b, input s);
 begin if (s) g[4:2]=b[2:0];
 g[1:0]=b[4:3];
 end endfunction always @(posedge clk) y <= g(b,s);
 endmodule
