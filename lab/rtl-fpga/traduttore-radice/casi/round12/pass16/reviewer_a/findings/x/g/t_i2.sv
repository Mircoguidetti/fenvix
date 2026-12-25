module t_i2(input clk, input signed [31:0] a, output logic signed [31:0] o); wire signed [31:0] n; wire signed [31:0] m; assign {n, m} = {32'sh80000000, 32'hffffffff}; assign o = n / m; endmodule
