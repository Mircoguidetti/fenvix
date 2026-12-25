module t_x9(input clk, input [7:0] a, b, output [15:0] y, z, q);
  parameter [3:0] P = 9; parameter Q = -4'sd2; parameter signed [3:0] R = 4'd12; assign y = a + P; assign z = a + Q; assign q = R + 16'sd0;
endmodule
