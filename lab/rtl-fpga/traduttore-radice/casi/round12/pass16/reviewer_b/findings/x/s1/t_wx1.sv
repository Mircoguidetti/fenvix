module t_wx1(input [1:0] s, output y, z); assign y = s ==? 2'b1x; assign z = s !=? 2'b?1; endmodule //S s=0;s=1;s=2;s=3 //O y,z //W 01 00 11 10
