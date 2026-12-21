module q(input clk, input [3:0] x, output [3:0] o0, output [3:0] o1);
  reg [3:0] a; reg [3:0] b;
  always @(negedge clk) a <= x;
  always @(negedge clk) b <= a + x;
  assign o0 = a; assign o1 = b;
endmodule
