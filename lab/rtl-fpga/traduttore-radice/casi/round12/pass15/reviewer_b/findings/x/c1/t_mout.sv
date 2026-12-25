module t_mout(input clk, input [3:0] a, output [7:0] y); logic [7:0] m [4]; assign m[0]=1; assign m[1]=2; assign m[2]=3; assign m[3]=4; assign y = m[a[1:0]] + a; endmodule
