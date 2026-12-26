module c9(input clk, input [2:0] x, input [7:0] y, input d, input [3:0] e, output reg [7:0] w);
  wire hit; assign hit = {x, y, x} >= 14'd4;
  always @(posedge clk) if (hit) w[x] <= d;
  always @(posedge clk) if (!hit) w[3:0] <= e;
endmodule
