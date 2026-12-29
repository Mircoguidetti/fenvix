module t(input logic clk, en, input logic [7:0] d, output logic [7:0] q); logic l; always_latch if (!clk) l = ~en; wire g = clk | l; always_ff @(posedge g) q <= d; endmodule
