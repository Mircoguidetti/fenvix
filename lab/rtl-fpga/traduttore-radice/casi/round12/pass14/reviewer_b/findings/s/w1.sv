module t_w1(input a, e, output y); wire sda; pullup(sda); assign sda = e ? 1'b0 : 1'bz; assign y = sda; endmodule
