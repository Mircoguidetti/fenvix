module t(input clk, input [5:0] n, output [39:0] y); wire [39:0] base = 40'd2; assign y = base**n; endmodule
