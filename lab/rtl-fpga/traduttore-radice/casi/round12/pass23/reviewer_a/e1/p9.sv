//# p9
module t(input clk, input [3:0] a, b, input signed [3:0] c, output [7:0] o, p, q, r, s, output u, v); assign o = (a + b) >> 1, p = {a + b} >> 1, q = a - b, r = c + a, s = a[0] ? c : 5'sd3; assign u = a - b > 4'd8, v = a + b > 5'd16; endmodule
