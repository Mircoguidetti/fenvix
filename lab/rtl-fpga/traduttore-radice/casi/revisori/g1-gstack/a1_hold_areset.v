module q(input clk, input rst, input [3:0] x, output [3:0] o0, output [3:0] o1);
  reg [3:0] k = 4'd3;
  reg [3:0] z = 4'd0;
  always @(posedge clk or posedge rst) if (rst) k <= 4'd5; else k <= k;
  always @(posedge clk) z <= x;
  assign o0 = k; assign o1 = z;
endmodule
