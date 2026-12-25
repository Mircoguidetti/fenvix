module t_cl(input clk, input [3:0] a, b, output y); wire [3:0] w = 4'b1zz0; assign y = ^w | a[0]; endmodule
