//C clk=4,ck2=2
module g5b(input clk, ck2, input [7:0] d, output logic [7:0] q);
 always_ff @(edge clk iff ck2) q <= d;
endmodule
