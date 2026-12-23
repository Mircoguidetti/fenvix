module q(input clk, input rst, input [3:0] x, output [3:0] o0, output [3:0] o1);
  reg [3:0] k; reg [3:0] z;
  always @(posedge clk or posedge rst) if (rst) k <= 4'd5;
  always @(posedge clk) z <= x;
  assign o0 = k; assign o1 = z;
endmodule
