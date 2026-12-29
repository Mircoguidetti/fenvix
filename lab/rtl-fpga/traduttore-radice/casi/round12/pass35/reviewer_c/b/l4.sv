module t(input clk, input sel, input ck2, input [3:0] d, output logic [3:0] q); wire g = sel ? clk : ck2; always_ff @(posedge g) q <= q + d; endmodule
