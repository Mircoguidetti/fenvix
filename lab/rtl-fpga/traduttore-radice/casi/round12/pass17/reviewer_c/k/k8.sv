module t(input [7:0] d, output logic y, z); localparam int L [3] = '{1, 5, 300}; assign y = d inside {L}; assign z = d inside {5, L}; endmodule
