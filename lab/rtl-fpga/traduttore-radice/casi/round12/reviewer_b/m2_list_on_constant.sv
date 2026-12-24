module n4(input clk, input [3:0] a, output reg [3:0] y, output reg [3:0] r);
  wire bypass = 1'b0;                 // option switched off in this version of the chip
  always @(bypass) if (bypass) y = a; else y = ~a;     // old list that misses `a`
  always @(posedge clk) r <= y;
endmodule
