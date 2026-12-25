module sn_iff_same(input clk, input e, input [7:0] d, output logic [7:0] q); always_ff @(posedge clk iff e or negedge clk iff e) q <= q + d; endmodule
