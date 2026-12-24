module ub5(input clk, input a, input b, input [7:0] s, input [127:0] v, output reg [69:0] p);
  wire z = a ? b : 1'bz;
  always @(posedge clk) p <= b ? v[s[6:0] -: 70] : {69'd0, (z === 1'bz)};
endmodule
