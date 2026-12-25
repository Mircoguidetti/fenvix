module v02(input clk, input [4:0] i0, input [4:0] i2, input signed [2:0] i4, output reg [127:0] r0, output reg [127:0] r2);
  always_ff @(posedge clk) r0[(i2[0:0]) -: 35] <= i0;
  always_ff @(posedge clk) r2[((3 - i2[3:0]) * 1 + 7) -: 19] <= (r2 | i4);
endmodule
