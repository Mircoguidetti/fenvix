module t(input [7:0] d, output logic y, z); localparam logic [7:0] L [3] = '{8'h1, 8'h80, 8'hff}; assign y = d inside {L}; assign z = !(d inside {L, [8'h20:8'h2f]}); endmodule
