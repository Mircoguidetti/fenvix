module t(input signed [7:0] d, input [7:0] a, output logic y, z); assign y = d >= a; assign z = d >= 8'h80; endmodule
