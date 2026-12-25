module t_m3(input clk, input signed [7:0] a, output logic z); localparam [7:0] K = 240; assign z = a inside {K, 3}; endmodule
