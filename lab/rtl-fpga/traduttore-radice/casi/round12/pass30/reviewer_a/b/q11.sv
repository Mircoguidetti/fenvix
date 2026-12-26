module q11(input clk, input [4:0] b, output reg [7:0] y);
 function [4:0] g(input [4:0] b);
 integer i;
 for (i=0;i<5;i=i+1) g[i]=b[4-i];
 endfunction always @(posedge clk) case (g(b)) 5'd1: y<=1;
 5'd4: y <= 2;
 5'd16: y<=3;
 default: y<= y+1;
 endcase endmodule
