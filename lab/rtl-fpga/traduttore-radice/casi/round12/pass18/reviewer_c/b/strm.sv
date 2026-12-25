module t(input [15:0] a, input [10:0] b, output [15:0] o, p, output [10:0] q, r, output [23:0] s);
 assign o = {<<8{a}}; assign p = {<<4{a}}; assign q = {<<4{b}}; assign r = {<<{b}}; assign s = {<<8{a, a[7:0]}}; endmodule
