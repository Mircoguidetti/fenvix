module t(input [7:0] d, output logic y, z); localparam logic [3:0] L [3] = '{4'h1, 4'h5, 4'hf}; assign y = d inside {L}; assign z = 0; endmodule
