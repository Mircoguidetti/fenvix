module t_e6(input clk, input [2:0] i, output logic [7:0] o); localparam [79:0] X = '1; assign o = X[{4'd9,i}+:8]; endmodule
