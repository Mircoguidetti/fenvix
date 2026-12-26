//C clk=2,ck2=6@1
module f9c(input clk, ck2, input [7:0] d, output logic [7:0] q);
 logic l; always_latch if (!ck2) l = d[0]; wire g = clk & l; always_ff @(posedge g) q <= d;
endmodule
