module f5(input clk, c2, input [7:0] d, output logic [7:0] q, r); logic l = 0; always_latch if (clk & 1'b0) l = 1; always_ff @(posedge l) q <= d; always_latch if (c2) r = d; endmodule
