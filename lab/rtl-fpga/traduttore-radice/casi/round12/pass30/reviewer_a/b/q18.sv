module q18(input clk, input [4:0] b, output reg [7:0] y [3]);
 function [4:0] g(input [4:0] b);
 integer i;
 for (i=0;i<5;i=i+1) g[i]=b[4-i];
 endfunction always @(posedge clk) begin y[0] <= g(b);
 y[1] <= $signed(g(b));
 y[2] <= g(b) ** 2 ;
 end endmodule
