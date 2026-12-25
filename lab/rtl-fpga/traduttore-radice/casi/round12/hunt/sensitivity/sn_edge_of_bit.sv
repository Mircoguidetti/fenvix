module sn_edge_of_bit(input clk, input [7:0] d, output logic [7:0] q, output logic [3:0] n); always_ff @(posedge clk) n <= n + 1; always_ff @(posedge n[1]) q <= q + d; endmodule
