module ra_two_edges(input clk, input [7:0] a, output logic [7:0] q); always @(posedge clk, negedge clk) q <= q + (clk ? a : 8'd1); endmodule
