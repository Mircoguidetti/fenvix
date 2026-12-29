module t(input clk, input e, input [1:0] a, input [2:0] b, output [3:0] w);
  reg [3:0] m [0:3]; always_latch if (e) m[a][2:0] = b; assign w = m[a][2:0] == 5 ? 1 : 2;
endmodule
