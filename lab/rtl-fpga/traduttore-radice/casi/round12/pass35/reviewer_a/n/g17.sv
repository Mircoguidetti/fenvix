module t(input [15:0] v, input [3:0] i, output y); wire [20:5] w=v; assign y=w[i%8]; endmodule
