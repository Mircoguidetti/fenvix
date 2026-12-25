module sn_iff_inverted(input clk, input e, f, input [7:0] d, output logic [7:0] q); wire c2 = ~clk; always_ff @(posedge clk iff e or negedge c2 iff f) q <= q + d; endmodule
