module so_initial_input(input clk, input [7:0] a, output logic [7:0] q); initial q = a + 1; always @(posedge clk) q <= q + a; endmodule
