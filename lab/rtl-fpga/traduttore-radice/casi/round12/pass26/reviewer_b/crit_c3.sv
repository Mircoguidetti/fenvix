//C clk=2,ck2=4@0
module c3(input clk, ck2, input [7:0] d, output logic [7:0] q);
  always_ff @(posedge clk iff ck2) q <= d;
  always @(posedge ck2) assert (d != 9);
endmodule
