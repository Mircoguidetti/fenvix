module t_wo(input clk, input [7:0] a, output [3:0] y); wire [7:0] n = 0, m = 5; assign y = {m / n > 0, m / n == 0, !(m % n), 1'b1}; endmodule
