module ra_clock_direct(input clk, input [7:0] a, output logic [7:0] q); always_ff @(posedge clk) q <= a + clk; endmodule
