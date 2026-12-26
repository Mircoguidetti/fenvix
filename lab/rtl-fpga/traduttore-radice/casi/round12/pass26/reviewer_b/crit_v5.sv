//C clk=2,ck2=2
module v5(input clk, ck2, input [7:0] d, output logic [7:0] q);
  wire en = ck2 & d[0];
  always_ff @(posedge clk iff en) q <= d;
endmodule
