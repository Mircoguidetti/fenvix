module t(input clk, input [1:0] a, output logic [3:0] y); logic [3:0] m [3] = '{1, 2, 3}; assign y = m[a]; endmodule
