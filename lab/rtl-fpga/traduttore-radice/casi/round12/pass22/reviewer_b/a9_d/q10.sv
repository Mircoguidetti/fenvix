module t(input clk, input [7:0] a, output [6:0] y1);
function [6:0] f4; input [3:0] x; begin case (x) 0: f4=1; 1: f4=2; 5: f4=4; 7: f4=3; 9: f4=7; 10: f4=7'h55; 11: f4=7'h22; 12: f4=7'h11; 13: f4=7'h71; endcase end endfunction assign y1=f4(a[3:0]); 
endmodule
