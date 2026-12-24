// round 28 (external, MEDIUM: a bench module with the name of a chip sub-module; the wrapper must stop)
// a chip with a helper module "inc8" used inside it
module inc8(input [7:0] a, output [7:0] y);
  assign y = a + 8'd1;
endmodule
module md(input clk, input [7:0] d, output reg [7:0] q);
  wire [7:0] y;
  inc8 c(.a(d), .y(y));
  initial q = 8'h00;
  always @(posedge clk) q <= y;
endmodule
