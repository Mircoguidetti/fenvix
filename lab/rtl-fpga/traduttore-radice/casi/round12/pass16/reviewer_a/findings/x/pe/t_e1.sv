module t_e1(input clk, output logic [7:0] o); wire [79:0] x = '1; wire [7:0] y = 78; assign o = x[y+:8]; endmodule
