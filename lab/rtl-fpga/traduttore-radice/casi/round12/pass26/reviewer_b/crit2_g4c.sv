//C clk=2,ck2=6@1
module g4c(input clk, ck2, input [7:0] d, output logic [7:0] q);
 always_ff @(posedge clk iff ck2 or negedge d[3]) q <= d;
endmodule
