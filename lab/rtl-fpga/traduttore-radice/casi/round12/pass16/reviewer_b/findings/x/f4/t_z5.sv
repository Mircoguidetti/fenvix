module t_z5(input signed [3:0] a, input [7:0] b, output i, j); assign i = a != b; assign j = a !=? 8'b0000_11??; endmodule //S a=15,b=15 //O i,j //W 0 0
