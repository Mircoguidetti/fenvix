
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
function [7:0] f(input [7:0] v, w); for (int i = 0; i < 4; i++) begin reg [7:0] t; if (i == 0) t = v; else t = t + w; f = t; end endfunction assign o = f(a, b); wire [7:0] y = a + 3 * b; assign e = y;
endmodule
