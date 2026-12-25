module t_i2(input signed [3:0] a, input [5:0] b, output [7:0] y, z, w); assign y = a & b; assign z = a | 8'sh0; assign w = (a == b) ? a : b; endmodule //S a=15,b=15 //O y,z,w //W 0f ff 0f
