module sh1(input clk, input [32:0] i, input [8:0] k, output reg [31:0] q, output reg [63:0] p, output [31:0] r, output [31:0] u);
  always @(posedge clk) q <= ((30 >> k) >>> i);
  always @(posedge clk) p <= ((30 >> k) >>> i);
  assign r = (30 >>> i); assign u = ((30 >> i[29:21]) >> i);
endmodule
