module i4(input clk, c2, input [7:0] d, output logic [7:0] q, r, s); wire f = d[0]; wire a = f | (clk & f); wire b = (clk & d[1]) | (~clk & d[1]);
always_ff @(posedge a) q <= d; always_ff @(posedge c2) r <= d; always_ff @(posedge b) s <= r; endmodule
