module t(input signed [7:0] a, input [7:0] u, output logic [7:0] y, z, w); assign y = (a >>> 1) + u; assign z = (a >>> 1) + 8'sd0; assign w = u[0] ? a >>> 1 : u; endmodule
