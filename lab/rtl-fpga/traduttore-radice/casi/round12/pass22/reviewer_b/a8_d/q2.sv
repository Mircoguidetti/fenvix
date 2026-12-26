module t(input clk, input [7:0] a, output reg [7:0] y2);
function [3:0] f4(input [1:0] x); case (x) 0: f4=1; 1: f4=2; 2: f4=4; endcase endfunction always @(posedge clk) y2<=f4(a[1:0]);
endmodule
