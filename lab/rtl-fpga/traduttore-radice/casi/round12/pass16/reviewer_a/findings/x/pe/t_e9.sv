module t_e9(input clk, input [2:0] i, output logic [7:0] o); wire [59:0] X = '1; wire [5:0] y = 57; assign o = X[y+:8]; endmodule
