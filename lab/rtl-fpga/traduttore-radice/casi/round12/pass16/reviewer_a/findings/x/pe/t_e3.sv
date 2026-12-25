module t_e3(input clk, input [79:0] x, output logic [7:0] o); wire [7:0] y = 78; assign o = x[y+:8]; endmodule
