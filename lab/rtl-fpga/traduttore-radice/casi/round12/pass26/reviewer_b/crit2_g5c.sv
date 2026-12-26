//C clk=2,ck2=6@1
module g5c(input clk, ck2, input [7:0] d, output logic [7:0] q);
 always_ff @(edge clk iff ck2) q <= d;
endmodule
