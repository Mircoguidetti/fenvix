module q10(input clk, input [4:0] b, input [7:0] d, output reg [7:0] y);
 function [4:0] g(input [4:0] b);
 integer i;
 for (i=0;i<5;i=i+1) g[i]=b[4-i];
 endfunction reg [7:0] m [0:31];
 always @(posedge clk) begin m[g(b)] <= d;
 y <= m[g(d[4:0])];
 end endmodule
