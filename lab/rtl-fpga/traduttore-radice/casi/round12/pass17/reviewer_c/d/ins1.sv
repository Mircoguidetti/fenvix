module t(input [7:0] a, input signed [3:0] s, output logic y, z, w); assign y = a inside {s}; assign z = a inside {[s:8'hff]}; assign w = a == s; endmodule
