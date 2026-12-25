module sd_var_index(input clk, input [2:0] i, input [7:0] a, output [15:0] y); wire [15:0] x; assign x[7:0] = a; assign x[15:8] = {8{x[i]}} ^ x[7:0]; assign y = x; endmodule
