module s2(input clk, input [7:0] a, output logic [7:0] q, r, s);
always @(posedge clk iff clk) q <= q + a;
always @(clk iff !clk) r <= r + a;
always @(clk iff a[0]) s <= s + q;
endmodule
