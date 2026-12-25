module t(input signed [7:0] d, output logic y, z); localparam logic signed [3:0] L [3] = '{-4'sd1, 4'sd5, 4'sd3}; assign y = d inside {L}; assign z = 0; endmodule
