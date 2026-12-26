module un2c(input clk, input en_n, input [7:0] a, output logic [7:0] q); initial q = 5; always @(posedge clk iff !en_n) q <= q + a; endmodule
module un2(input clk, input [7:0] a, output logic [7:0] q); wire e; un2c u(clk, e, a, q); endmodule
