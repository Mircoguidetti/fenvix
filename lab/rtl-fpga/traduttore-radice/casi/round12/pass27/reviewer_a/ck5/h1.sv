module h1(input clk, input [7:0] d, output logic [7:0] q); always_ff @(posedge clk iff !clk) q <= d; endmodule
