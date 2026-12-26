module t14(input clk, input [7:0] a, output wire [7:0] y); assign y[3:0] = a[0] ? a[3:0] : 4'bz; assign y[3:0] = a[0] ? 4'bz : a[7:4]; assign y[7:4]=0; endmodule
