
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
function [7:0] f(input [7:0] x, y); reg [7:0] t; begin t = x - y; f = t; end endfunction assign o = f(f(a, b), f(b, a)); wire [7:0] z = (a - b) - (b - a); assign e = z;
endmodule
