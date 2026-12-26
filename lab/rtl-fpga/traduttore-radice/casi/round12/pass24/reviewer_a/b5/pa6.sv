module pa6(input clk, input [7:0] a, b, input signed [3:0] s, input signed [7:0] t, input [3:0] n, output e1, e2, e3, e4, e5, output [7:0] o);
wire [15:0] y = -2 ** 2; assign e1 = y != 4; wire q = !a == b; assign e2 = q != ((a == 0) == b); wire [7:0] r = a - b - t; assign e3 = r != 8'(a + ~b + 1 + ~t + 1); wire v = a < b < 3; assign e4 = !v; wire w = |a & b[0]; assign e5 = w != ((a != 0) & b[0]); assign o = 0;
endmodule
