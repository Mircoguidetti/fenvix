module lp2(input clk, rst, input [3:0] d, output [3:0] q); logic [3:0] m, s; always_latch if (!clk) m = d; always_latch if (clk) s = m; assign q = s; endmodule
