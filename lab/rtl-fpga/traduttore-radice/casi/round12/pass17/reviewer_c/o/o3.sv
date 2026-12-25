module t(input clk, input signed [31:0] a, output logic signed [31:0] y, z); wire signed [31:0] n = -1; assign y = a / n; assign z = a % n; endmodule
