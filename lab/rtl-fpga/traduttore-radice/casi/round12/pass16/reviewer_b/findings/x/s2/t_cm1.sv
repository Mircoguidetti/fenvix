module t_cm1(input [3:0] a, b, output [3:0] y, output z, output [4:0] w); assign y = (a + b) >> 1; assign z = (a + b) > 4'd15; assign w = {a + b}; endmodule //S a=15,b=3 //O y,z,w //W 1 0 2
