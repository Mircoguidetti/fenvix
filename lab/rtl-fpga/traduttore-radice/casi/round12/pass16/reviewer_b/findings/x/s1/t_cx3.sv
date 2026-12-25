module t_cx3(input [1:0] s, output y, z); assign y = s === 2'b1x; assign z = s !== 2'bxx; endmodule //S s=0;s=1;s=2;s=3 //O y,z //W y=0 z=1 always
