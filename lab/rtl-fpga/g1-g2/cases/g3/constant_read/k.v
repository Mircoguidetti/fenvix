module k(input clk, input [3:0] in, output [3:0] mask, output [3:0] y, output reg [3:0] q);
  assign mask = 4'h7; assign y = in & mask ^ q; initial q = 0;
  always @(posedge clk) q <= q + in;
endmodule
