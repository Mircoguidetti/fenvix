module orgate(input clk, en, input [3:0] d, output logic [3:0] q); logic l; always_latch if (clk) l = ~en; wire g = clk | l; always_ff @(posedge g) q <= q + d; endmodule
