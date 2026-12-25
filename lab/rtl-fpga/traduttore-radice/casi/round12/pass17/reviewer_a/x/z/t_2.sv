module t_2(input clk, input [7:0] a, output logic [7:0] y); logic [7:0] m [2] = '{9, 8}; always @* m[0] = 3; assign y = m[0]; endmodule
