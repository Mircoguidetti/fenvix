module s3(input clk, en, input [7:0] a, output logic [7:0] q, r, s);
always @(posedge clk iff !en) q <= q + a;
always @(clk iff en) r <= r + a;
always @(a iff en) s <= s + a;
endmodule
