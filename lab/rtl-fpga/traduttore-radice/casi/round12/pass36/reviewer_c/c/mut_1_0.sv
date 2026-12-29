module t(input logic clk, input logic [15:0] d, output logic [15:0] q); logic [15:0] m, s; always_latch if (!clk) m <= d * 3; always_latch if (!clk) s <= m + 1; assign q = s; endmodule
