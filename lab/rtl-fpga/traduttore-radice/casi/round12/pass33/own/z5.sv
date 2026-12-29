module t(input signed [1:0] n, input [7:0] s, output y, z); wire [6:2] v = s; assign y = v[n]; assign z = s[n]; endmodule
