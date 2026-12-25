module t_i4(input signed [3:0] a, output [15:0] y, z); wire signed [15:0] t = a <<< 2; assign y = t; assign z = {8{a[3]}} * 1'b1; endmodule //S a=15 //O y,z //W fffc ff
