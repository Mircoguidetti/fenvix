module t(input clk, input [3:0] d, output logic [3:0] q, output logic en); logic [3:0] x; always @(posedge clk) x = d; always @(posedge clk) en = !en; always_latch if (en) q = x; endmodule
