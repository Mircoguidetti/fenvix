module t(input signed [3:0] a, input signed [7:0] b, input [7:0] c, output logic y, z, w); assign y = a inside {b, c}; assign z = a inside {[-2:8'h0f]}; assign w = a inside {b}; endmodule
