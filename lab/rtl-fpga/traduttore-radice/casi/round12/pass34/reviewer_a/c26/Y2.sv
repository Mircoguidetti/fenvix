module t(input clk, input [3:0] e, input [1:0] a, input [2:0] b, output [3:0] w);
  reg [3:0] m [0:3]; for (genvar i=0;i<4;i++) always_latch if (e[i]) m[i][2:0] = b; assign w = m[a];
endmodule
