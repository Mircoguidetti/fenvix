module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
function [7:0] f(input [7:0] x); reg [7:0] t; begin t = x+1; f=t*2; if (x[0]) f=f+1; end endfunction
assign y=f(a)+f(b); assign r=8'(2*(a+1)+a[0])+ 8'(2*(b+1)+b[0]);

endmodule
