module t(input clk, input [7:0] d, output logic [7:0] q); wire k=1; wire h=~k; logic [7:0] m; always_latch if (h) m = d; always_ff @(posedge clk) q <= q + m + 1; endmodule
