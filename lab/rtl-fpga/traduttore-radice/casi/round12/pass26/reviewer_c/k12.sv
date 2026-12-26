module k12(input clk, en, f, input [7:0] a, output logic [7:0] q, r);
always @(posedge clk iff en) q <= q + a;
assign r = en ? q : a;
endmodule
