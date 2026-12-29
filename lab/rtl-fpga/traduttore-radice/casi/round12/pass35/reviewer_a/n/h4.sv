module t(input [7:0] v, input [2:0] s, output y); wire [8:1] d=v; assign y=d[3'd3*s]; endmodule
