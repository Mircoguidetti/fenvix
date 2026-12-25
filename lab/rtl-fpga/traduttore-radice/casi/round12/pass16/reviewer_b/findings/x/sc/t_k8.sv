module t_k8(input clk, input [1:0] a, output logic [3:0] y); logic [3:0] m; initial m = 4'b0110; assign y = {4{m[a]}}; endmodule
