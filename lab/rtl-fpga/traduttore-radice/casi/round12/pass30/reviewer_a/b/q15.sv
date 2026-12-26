module q15(input clk, input [4:0] b, output reg [7:0] y);
 function [4:0] g(input [4:0] b);
 reg [4:0] t;
 integer i;
 begin for (i=0;i<5;i=i+1) t[i]=b[4-i];
 g = -t;
 if (t < 5'd7) g = ~t;
 end endfunction always @(posedge clk) y <= g(b);
 endmodule
