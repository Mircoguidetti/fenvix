
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
function [7:0] f(input [7:0] x); begin f = x; if (x[0]) disable f; f = x + 1; end endfunction assign o = f(a); wire [7:0] z = a[0] ? a : a + 1; assign e = z;
endmodule
