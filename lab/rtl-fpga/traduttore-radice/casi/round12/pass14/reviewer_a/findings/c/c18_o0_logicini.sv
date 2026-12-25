module t(input clk, input [7:0] d, output logic [7:0] q); logic [7:0] a = 3; logic [7:0] b = a + 1; initial q = b; always_ff @(posedge clk) q <= q + d; endmodule
