// pw1 pow neg
module t(input [7:0] a, output logic [7:0] g, h); logic signed [3:0] e; assign e = a[3:0]; logic signed [7:0] b; assign b = 8'sd2; assign g = b ** e; assign h = e < 0 ? 0 : 8'(1 << e[2:0]); endmodule
