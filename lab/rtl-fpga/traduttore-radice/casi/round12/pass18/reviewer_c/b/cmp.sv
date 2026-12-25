module t(input [7:0] a, input signed [7:0] s, input byte b, input int unsigned k, output o1,o2,o3,o4,o5,o6,o7,o8);
 assign o1 = a == -1; assign o2 = s == -1; assign o3 = s == 8'hff; assign o4 = b < a; assign o5 = b < s; assign o6 = k > -1; assign o7 = s > k; assign o8 = a == '1; endmodule
