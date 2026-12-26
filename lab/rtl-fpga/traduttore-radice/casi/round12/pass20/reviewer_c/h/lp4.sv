module c #(parameter P = 1)(input signed [7:0] a, output signed [15:0] o, output l); assign o = a * P; assign l = a < P; endmodule
module t_lp4(input clk, input signed [7:0] a, output [15:0] o, p, q, output l, m, n); c #(-2) x(a, o, l); c #(4'd3) y(a, p, m); c #(4'sd7) z(a, q, n); endmodule
