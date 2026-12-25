module ra_enable_glitch(input clk, input [7:0] a, output logic [7:0] q, r); logic e; wire g = clk & e; always_ff @(posedge clk) begin e <= a[0]; q <= a; end always_ff @(posedge g) r <= q; endmodule
