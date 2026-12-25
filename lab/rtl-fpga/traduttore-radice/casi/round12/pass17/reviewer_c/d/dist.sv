module t(input signed [3:0] s, output logic y, z); assign y = s inside {4'd15}; assign z = s inside {[4'd8:4'd15]}; endmodule
