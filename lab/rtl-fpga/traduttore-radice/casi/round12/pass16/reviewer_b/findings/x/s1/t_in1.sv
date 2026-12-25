module t_in1(input [2:0] s, output y); assign y = s inside {3'b1x0, [1:2]}; endmodule //S s=0;s=1;s=2;s=3;s=4;s=5;s=6;s=7 //O y //W 0 1 1 0 1 0 1 0
