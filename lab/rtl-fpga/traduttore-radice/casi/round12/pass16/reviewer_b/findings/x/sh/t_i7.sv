module t_i7(input signed [7:0] a, output o, p, q); assign o = a > 8'd3; assign p = a > 3; assign q = a > -8'd3; endmodule //S a=249;a=2;a=254 //O o,p,q //W 1 0 0(249>253 no) ; 0 0 0 ; 1 0 1
