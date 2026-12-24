module m2(input clk, input [3:0] x, z, output reg [3:0] y, output [3:0] q);
  wire bypass = 1'b0;
  always @(bypass) if (bypass) y = x; else y = z;
  mux1 r(clk, x, z, q);
endmodule
