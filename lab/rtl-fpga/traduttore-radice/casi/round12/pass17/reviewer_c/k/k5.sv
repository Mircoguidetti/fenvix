module t(input signed [3:0] d, output logic y, z); localparam logic [7:0] L [3] = '{8'h1, 8'h0f, 8'hf0}; assign y = d inside {L}; assign z = 0; endmodule
