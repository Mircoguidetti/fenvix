module t(input clk, input [3:0] d, output logic [3:0] y, output logic [3:0] z); struct packed { logic [1:0] a, b; } s; assign s.a = d[1:0]; assign y = s; assign z = 0; endmodule
