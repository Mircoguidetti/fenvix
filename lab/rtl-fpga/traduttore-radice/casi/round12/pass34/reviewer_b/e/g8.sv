module t(input logic clk, input logic [3:0] a, b, output logic y, z, w); assign y = a - b < 0; assign z = a - b > a; assign w = (a + b) == 5'd16; endmodule
