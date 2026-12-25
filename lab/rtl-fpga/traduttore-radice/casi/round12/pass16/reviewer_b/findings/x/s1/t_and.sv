module t_and(input a, output y, z); assign y = a & 1'bz; assign z = a | 1'bx; endmodule //S a=0;a=1 //O y,z //W y 0 x  z x 1
