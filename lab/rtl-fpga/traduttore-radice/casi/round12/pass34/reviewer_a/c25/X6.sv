module t(input clk, input e, input [3:0] a, input [3:0] b, output [3:0] w);
  reg [3:0] m [0:3]; always_latch if (e) m[a[2:1]][1:0] = b[1:0]; assign m[0][3:2] = 0; assign w = m[a[2:1]];
endmodule
