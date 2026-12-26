module q9(input [4:0] b, output [7:0] y, output [2:0] z);
 function [4:0] g(input [4:0] b);
 integer i;
 for (i=0;i<5;i=i+1) g[i]=b[4-i];
 endfunction assign y = {3'b0, g(b)};
 reg [7:0] m [0:31];
 assign z = g(b) % 7;
 endmodule
