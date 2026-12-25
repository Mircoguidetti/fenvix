module t_sg3(input signed [3:0] a, output y); logic [7:0] u; assign u = {a}; assign y = a[3:0] == -4'sd1; endmodule //S a=15;a=1 //O y //W 1 0
