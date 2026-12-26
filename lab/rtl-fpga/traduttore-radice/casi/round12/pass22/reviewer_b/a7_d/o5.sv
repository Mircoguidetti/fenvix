module t(input clk, input [7:0] a, input c, output reg [7:0] y,y1,y2,y3);
function [7:0] f3(input [7:0] x); integer i; begin for (i=0;i<8;i=i+1) if (x[i]) f3=i; end endfunction always @* y=f3(a);
function [3:0] f4(input [1:0] x); case (x) 0: f4=1; 1: f4=2; 2: f4=4; endcase endfunction assign y1=f4(a[1:0]); always @(posedge clk) y2<=f4(a[1:0]);
function [3:0] f5(input [1:0] x); f5[2:0]=x+1; endfunction always @(posedge clk) y3<=f5(a[1:0]);
endmodule
