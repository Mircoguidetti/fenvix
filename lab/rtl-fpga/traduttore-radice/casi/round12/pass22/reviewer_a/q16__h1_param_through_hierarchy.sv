// h1 param through hierarchy
module c #(parameter P=1)(input [7:0] d); localparam Q = P * 2; wire [P-1:0] w = d; endmodule
module t(input [7:0] a, output [15:0] g, h); c #(3) u(a); c #(.P(5)) v(a); assign g = u.P + v.Q + $bits(v.w) + u.w; assign h = 3 + 10 + 5 + a[2:0]; endmodule
