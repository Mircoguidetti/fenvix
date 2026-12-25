module t(input signed [3:0] a, output logic y, z); localparam [7:0] L = 8'h0f; assign y = a inside {L}; assign z = a inside {[L-1:L]}; endmodule
