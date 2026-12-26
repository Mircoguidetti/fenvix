module lp1(input clk, rst, output [3:0] q); logic [3:0] m, s; always_latch if (!clk) m = rst ? 4'd0 : s + 4'd1; always_latch if (clk) s = m; assign q = s; endmodule
