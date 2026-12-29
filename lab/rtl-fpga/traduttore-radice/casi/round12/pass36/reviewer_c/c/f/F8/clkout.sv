module t(input logic clk, en, output logic co, output logic [3:0] q); logic l; always_latch if (!clk) l = en; assign co = clk & l; always_ff @(posedge co) q <= q + 1; endmodule
