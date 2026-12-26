
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
function [3:0] f(input [3:0] x); f = x + 1; endfunction assign o = f(a); wire [3:0] z = a[3:0] + 1; assign e = z;
endmodule
