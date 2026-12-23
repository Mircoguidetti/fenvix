module t(input clk, input rst_n, input [3:0] x, output [3:0] y, output reg [3:0] k);
  wire rst = ~rst_n; reg [3:0] q;
  always @(posedge clk or posedge rst) if (!rst_n) q <= 4'd0; else q <= x;
  always @(posedge clk) k <= x; assign y = q;
endmodule
