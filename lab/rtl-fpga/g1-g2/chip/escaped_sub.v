// round 29 (gstack, LOW: a sub-module with an escaped name)
// a helper module with an escaped name (as in synthesized netlists)
module \inc8$1 (input [7:0] a, output [7:0] y);
  assign y = a + 8'd1;
endmodule
module md(input clk, input [7:0] d, output reg [7:0] q);
  wire [7:0] y;
  \inc8$1 c(.a(d), .y(y));
  initial q = 8'h00;
  always @(posedge clk) q <= y;
endmodule
