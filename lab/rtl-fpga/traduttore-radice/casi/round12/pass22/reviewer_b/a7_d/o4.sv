module t(input clk, input [7:0] a, input c, output reg [7:0] y,y1,y2,y3);
task k1(input [7:0] x, output [7:0] r); reg [7:0] tmp; begin if (x[0]) tmp=x; r=tmp; end endtask always @(posedge clk) k1(a,y);
function [7:0] f1(input [7:0] x); reg [7:0] tmp; begin tmp[x[2:0]]=1; f1=tmp; end endfunction always @(posedge clk) y1<=f1(a);
function [7:0] f2(input [7:0] x); begin f2[x[2:0]]=x[7]; end endfunction always @(posedge clk) y2<=f2(a);
function [7:0] f3(input [7:0] x); integer i; begin for (i=0;i<8;i=i+1) if (x[i]) f3=i; end endfunction always @(posedge clk) y3<=f3(a);
endmodule
