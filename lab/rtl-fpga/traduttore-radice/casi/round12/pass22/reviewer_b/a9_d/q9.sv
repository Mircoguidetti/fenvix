module t(input clk, input [7:0] a, output [3:0] y1);
function [3:0] f4; input [3:0] x; begin case (x) 0: f4=1; 1: f4=2; 5: f4=4; endcase end endfunction assign y1=f4(a[3:0]); 
endmodule
