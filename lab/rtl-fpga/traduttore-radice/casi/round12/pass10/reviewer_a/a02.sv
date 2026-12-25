// row counted from the end with sub, whole wrap
module a02(input clk, input [2:0] r, input [1:0] c, input [3:0] d, input we, output [3:0] q, output reg [127:0] t);
  always @(posedge clk) if (we) t[(7 - r)*16 + (3 - c)*4 +: 4] <= d;
  assign q = t[127 - (r*16 + c*4) -: 4];
endmodule
