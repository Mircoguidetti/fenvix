module t(input clk, input rst_n, input en, input [7:0] d, output logic [7:0] q); always_latch if (!rst_n) q = 0; else if (en & clk) q = d; endmodule
