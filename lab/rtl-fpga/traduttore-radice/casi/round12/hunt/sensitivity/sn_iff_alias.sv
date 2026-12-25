module sn_iff_alias(input clk, input e, f, input [7:0] d, output logic [7:0] q); wire c2 = clk; always_ff @(posedge clk iff e or posedge c2 iff f) q <= q + d; endmodule
