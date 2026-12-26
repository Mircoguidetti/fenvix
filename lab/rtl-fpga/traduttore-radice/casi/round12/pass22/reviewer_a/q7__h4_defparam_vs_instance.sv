// h4 defparam vs instance
module sub #(parameter P = 1)(input [7:0] a, output [7:0] o); assign o = a + P; endmodule
module t(input [7:0] a, output [7:0] g, h); sub #(.P(2)) u(a, g); defparam u.P = 5; assign h = a + 5; endmodule
