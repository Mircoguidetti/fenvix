module qa5(input clk, input [7:0] a, b, input signed [3:0] s, input signed [7:0] t, input [3:0] n, output e1, e2, e3, e4, e5, output [7:0] o);
wire signed [7:0] q = t / s; wire signed [7:0] r = t % s; assign e1 = s != 0 && 8'(q * s + r) != t; assign e2 = s != 0 && r != 0 && r[7] != t[7]; wire [7:0] u = t / 8'd3; assign e3 = u != 8'($unsigned(t) / 3); wire signed [7:0] v = t / 3; assign e4 = v * 3 - t > 2 || t - v * 3 > 2; assign e5 = 8'(-t / 2) != 8'(-(t / 2)) && t != -128; assign o = 0;
endmodule
