module t(input logic clk, input logic [3:0] a, input logic signed [3:0] b, output logic [7:0] y, z, w); assign y = -a; assign z = a * b; assign w = b / 4'sd2 + a[0]; endmodule
