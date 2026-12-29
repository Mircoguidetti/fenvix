module t(input clk, input [3:0] d, output logic [3:0] a, b, output logic [3:0] c); always_latch if (!clk) a <= d; always_latch if (clk) b <= a + 1; always_ff @(posedge clk) c <= b; endmodule
