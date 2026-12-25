module t_k1(input [7:0] a, output [15:0] y, z, w); assign y = {<<{a}}; assign z = {>>{a}}; assign w = 16'({<<{a}}); endmodule //S a=1 //O y,z,w //W 8000 0100 0080
