module t(input [15:0] v, input [3:0] i, output y); wire [0:15] w=v; assign y=w[i*2]; endmodule
