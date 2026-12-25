module t_wc(input clk, input [7:0] a, output [7:0] y); wire [2:0] n = 5; wire [4:0] v = 5'h1f; assign y = {a[6:0], v[n]}; endmodule
