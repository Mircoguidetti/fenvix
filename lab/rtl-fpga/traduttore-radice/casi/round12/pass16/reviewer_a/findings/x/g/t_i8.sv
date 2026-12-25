module t_i8(input clk, input signed [63:0] a, output logic signed [63:0] o); wire signed [63:0] m; assign m[63:0] = '1; wire signed [63:0] n = 64'h8000000000000000; assign o = n / m; endmodule
