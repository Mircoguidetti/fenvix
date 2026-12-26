//# m11
module t(input clk, input [7:0] a, output logic [15:0] o, p); let mx(x, y) = x > y ? x : y; assign o = mx(a[3:0], a[7:4]) + mx(4'd3, a); assign p = 16'(signed'(a)) + 16'(a[3:0] + 4'd9) + {<<4{a}}; endmodule
