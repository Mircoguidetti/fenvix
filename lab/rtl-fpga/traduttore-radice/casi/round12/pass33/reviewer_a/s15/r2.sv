module t(input clk, input [3:0] a, output logic [3:0] y, z, w); always_latch if (clk) y = a + z; always_ff @(negedge clk) z <= y; always_ff @(posedge clk) w <= y; endmodule
