module sn_iff_wide(input clk, input [3:0] e, input [7:0] d, output logic [7:0] q); always_ff @(posedge clk iff e) q <= q + d; endmodule
