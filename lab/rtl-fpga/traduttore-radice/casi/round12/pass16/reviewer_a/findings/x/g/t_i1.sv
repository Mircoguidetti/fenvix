module t_i1(input clk, input signed [31:0] a, output logic signed [31:0] o); struct packed { logic signed [31:0] n, m; } y; assign y = {32'sh80000000, 32'hffffffff}; assign o = y.n / y.m; endmodule
