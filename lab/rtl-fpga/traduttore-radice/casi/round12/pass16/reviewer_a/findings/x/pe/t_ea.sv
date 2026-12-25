module t_ea(input clk, input [79:0] a, output logic [7:0] o); logic [79:0] x; always_ff @(posedge clk) x <= a; wire [7:0] y = 78; assign o = x[y+:8]; endmodule
