module ii1(input en, input d, input [7:0] a, output logic [7:0] q); always @(posedge d iff en) q <= q + a; endmodule
