module t_ne(input clk, input signed [7:0] a, output logic z); logic [7:0] r = 8'hf0; assign z = a inside {r, 3}; endmodule
