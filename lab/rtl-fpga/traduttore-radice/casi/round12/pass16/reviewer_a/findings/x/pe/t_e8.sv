module t_e8(input clk, input [2:0] i, output logic [7:0] o); wire [19:0] X = '1; wire [4:0] y = 17; assign o = X[y+:8]; endmodule
