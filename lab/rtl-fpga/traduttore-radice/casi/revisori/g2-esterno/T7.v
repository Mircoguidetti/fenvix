module t(input clk, input rst, input [3:0] x, output [3:0] y, output reg [3:0] k);
  wire rst_n = ~rst; reg [3:0] q = 4'd3;
  always @(posedge clk or negedge rst_n) if (rst) q <= 4'd9; else q <= x;
  always @(posedge clk) k <= x; assign y = q;
endmodule
