//C clk=2,ck2=2
module v1(input clk, ck2, input [7:0] d, output logic [7:0] q);
  always_ff @(posedge clk iff !ck2) q <= d;
endmodule
