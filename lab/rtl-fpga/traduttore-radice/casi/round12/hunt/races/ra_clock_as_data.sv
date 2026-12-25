module ra_clock_as_data(input clk, input [7:0] a, b, output logic [7:0] q, r); wire [7:0] w = clk ? a : b; always_ff @(posedge clk) q <= w; always_ff @(negedge clk) r <= w; endmodule
