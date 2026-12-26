//C clk=2,ck2=2
module c5(input clk, ck2, input [7:0] d, output logic [7:0] q, output logic t);
  always_ff @(posedge clk iff ck2) q <= d;
  always_ff @(posedge ck2) t <= ~t;
endmodule
