//C clk=2,ck2=2
module f8a(input clk, ck2, input [7:0] d, output logic [7:0] q);
 logic l; always_latch if (!ck2) l = d[0]; always_ff @(posedge clk iff l) q <= d;
endmodule
