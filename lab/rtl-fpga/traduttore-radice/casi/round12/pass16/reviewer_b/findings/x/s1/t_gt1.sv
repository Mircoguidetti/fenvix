module t_gt1(input [1:0] s, output y, z); assign y = s < 2'b1x; assign z = &{s, 1'bx}; endmodule //S s=0;s=1;s=2;s=3 //O y,z //W y=x, z=0 or x
