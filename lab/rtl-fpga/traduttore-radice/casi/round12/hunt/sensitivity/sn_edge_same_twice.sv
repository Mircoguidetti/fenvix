module sn_edge_same_twice(input clk, input [7:0] d, output logic [7:0] q); always_ff @(posedge clk or posedge clk) q <= q + d; endmodule
