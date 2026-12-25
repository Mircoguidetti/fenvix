module t_rd1(input [2:0] i, input [7:0] v, output y); assign y = v[i + 1]; endmodule //S i=7,v=255;i=6 //O y //W x 1
