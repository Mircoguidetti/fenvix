// us5 static fn in assign incomplete
module t(input clk, input [7:0] a, output logic [7:0] g, h); function [7:0] f(input [7:0] x); if (x[0]) f = x; endfunction assign g = f(a); logic [7:0] m; always_latch if (a[0]) m = a; assign h = m; endmodule
