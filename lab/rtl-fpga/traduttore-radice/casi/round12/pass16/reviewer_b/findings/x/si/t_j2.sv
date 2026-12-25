module t_j2(input [1:0] a, b, output y, z); assign y = a -> b; assign z = a <-> b; endmodule //S a=2,b=1;a=2,b=0;a=0,b=0 //O y,z //W 1 1; 0 0; 1 1
