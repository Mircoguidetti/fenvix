module t(input clk, input [7:0] a, output reg [7:0] y2);
function [7:0] f3(input [7:0] x); integer i; begin for (i=0;i<8;i=i+1) if (x[i]) f3=i; end endfunction always @* y2=f3(a);
endmodule
