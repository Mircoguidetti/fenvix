module t(input [15:0] v, input [2:0] i, output y); wire [16:1] w=v; assign y=w[(i*4'd4)+4'd1]; endmodule
