module sn_alias_both(input clk, input [7:0] d, output logic [7:0] q); wire c2 = clk; always_ff @(posedge clk or negedge c2) q <= q + d; endmodule
