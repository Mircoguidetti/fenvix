//C clk=2,ck2=6@1
module f7c(input clk, ck2, input [7:0] d, output logic [7:0] q);
 logic l; always_latch if (!clk) l = ck2; always_ff @(posedge clk iff l) q <= d;
endmodule
