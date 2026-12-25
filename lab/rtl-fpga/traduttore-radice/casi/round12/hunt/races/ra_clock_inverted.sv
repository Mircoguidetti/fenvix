module ra_clock_inverted(input clk, input [7:0] a, output logic [7:0] q, r); wire n = ~clk; always_ff @(posedge clk) q <= a + n; always_ff @(posedge n) r <= a + clk; endmodule
