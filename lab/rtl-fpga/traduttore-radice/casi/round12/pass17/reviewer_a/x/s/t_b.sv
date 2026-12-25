module t_b(input clk, input [7:0] a, output logic [7:0] o); wire [95:0] m [2]; assign m[0] = '1; assign m[1] = {12{a}}; wire [6:0] n = 90; wire k = 0; assign o = m[k][n +: 8]; endmodule
