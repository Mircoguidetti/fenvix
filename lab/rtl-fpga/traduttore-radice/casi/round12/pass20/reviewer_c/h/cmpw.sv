module t_cmpw(input clk, input [3:0] a, b, output o, p, q, r); assign o = a + b > 15; assign p = a + b > 4'd15; assign q = (a - b) < 0; assign r = (a - b) >> 1 == 7; endmodule
