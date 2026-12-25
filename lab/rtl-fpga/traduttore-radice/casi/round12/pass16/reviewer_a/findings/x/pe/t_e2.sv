module t_e2(input clk, output logic [7:0] o); wire [79:0] x = '1; assign o = x[78+:8]; endmodule
