module t_v1(input clk, input signed [3:0] a, b, output [7:0] y, z, output signed [7:0] w);
  wire signed [3:0] m = a + b; assign y = {m}; assign z = m[3:0]; assign w = m[3:0];
endmodule
