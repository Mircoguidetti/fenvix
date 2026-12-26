module un1(input clk, input [7:0] a, output logic [7:0] q); wire nc; initial q = 5; always @(posedge clk iff !nc) q <= q + 1; endmodule
