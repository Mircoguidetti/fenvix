module t(input signed [7:0] d, output logic y); localparam [7:0] A = 8'h80, B = 8'hbf; assign y = d inside {[A:B]}; endmodule
