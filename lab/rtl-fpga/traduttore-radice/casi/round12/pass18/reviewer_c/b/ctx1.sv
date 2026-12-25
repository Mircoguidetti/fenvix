module t(input [3:0] a,b, input [7:0] c, output o1,o2,o3,o4,o5, output [7:0] p, q);
 assign o1 = ~a == c; assign o2 = -a == c; assign o3 = (a+b) > c; assign o4 = (a-b) < 0; assign o5 = a - b < 1'b1; assign p = ~a & c; assign q = -(a) >> 1; endmodule
