module pb1(input clk, input [7:0] a, b, input signed [3:0] s, input signed [7:0] t, input [3:0] n, output e1, e2, e3, e4, e5, output [7:0] o);
int y; assign y = int'(s); assign e1 = y != {{28{s[3]}}, s}; assign e2 = (byte'(a) < 0) != a[7]; assign e3 = shortint'({a, b}) != signed'({a, b}); assign e4 = int'(a[3:0]) < 0; assign e5 = 8'(s) != {{4{s[3]}}, s}; assign o = 0;
endmodule
