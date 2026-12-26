module qa1(input clk, input [7:0] a, b, input signed [3:0] s, input signed [7:0] t, input [3:0] n, output e1, e2, e3, e4, e5, output [7:0] o);
function [7:0] f(input [7:0] x, input c); logic [7:0] k; begin if (c) k = x; f = k; end endfunction wire [7:0] y = f(a, n[0]); logic [7:0] z; always_latch if (n[0]) z = a; assign e1 = y != z; assign {e2,e3,e4,e5} = 0; assign o = y;
endmodule
