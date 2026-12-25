module sn_iff_alias_plain(input clk, input e, input [7:0] d, output logic [7:0] q); wire c2 = clk; always_ff @(posedge c2 iff e or posedge clk) q <= q + d; endmodule
