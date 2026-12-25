module t_w3(input a, e, output y); wire w; assign (pull1, pull0) w = a; assign w = e ? ~a : 1'bz; assign y = w; endmodule
