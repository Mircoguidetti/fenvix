module t(input [15:0] v, input signed [2:0] i, output y); wire [16:1] w=v; assign y=w[(i*4'sd2)]; endmodule
