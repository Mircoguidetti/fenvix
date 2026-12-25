module t_wd(input clk, input [7:0] a, output [7:0] y); wire [2:0] n = 5; assign y = a[4:0] >> n | {7'd0, a[n + 3'd4]}; endmodule
