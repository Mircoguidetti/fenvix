module t_k7(input [7:0] a, output [15:0] y, output [7:0] z); wire [15:0] t = {<<{a}}; assign y = t; assign z = {<<{a[3:0], a[7:4]}}; endmodule //S a=1 //O y,z //W 8000 08
