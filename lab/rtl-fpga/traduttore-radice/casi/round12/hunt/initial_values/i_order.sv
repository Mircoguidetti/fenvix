module i_order(input clk, input d, output logic [7:0] q); logic [7:0] a = 1; initial a = a + 5; initial a = a * 2; initial q = a; always_ff @(posedge clk) q <= q + d; endmodule
