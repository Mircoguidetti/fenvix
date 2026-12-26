module v8(input clk, en, input [7:0] a, output logic [7:0] q, output logic [7:0] r);
wire c2 = clk ^ en; wire c3 = clk | en;
always @(posedge c2) q <= q + a; always @(negedge c3) r <= r ^ q;
endmodule
