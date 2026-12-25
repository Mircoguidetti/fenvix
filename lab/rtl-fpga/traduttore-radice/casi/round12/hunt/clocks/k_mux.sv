module k_mux(input clk, clk2, input s, input [7:0] d, output logic [7:0] r); logic sr; always_ff @(negedge clk) sr <= s; wire g = sr ? clk : clk2; always_ff @(posedge g) r <= r + d; endmodule
