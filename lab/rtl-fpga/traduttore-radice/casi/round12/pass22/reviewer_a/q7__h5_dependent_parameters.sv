// h5 dependent parameters
module sub #(parameter P = 1, Q = P * 2, localparam R = Q + 1)(input [7:0] a, output [7:0] o); assign o = a + P + Q + R; endmodule
module t(input [7:0] a, output [7:0] g, h, g1, h1); sub #(3) u(a, g); assign h = a + 3 + 6 + 7; sub #(.Q(4)) v(a, g1); assign h1 = a + 1 + 4 + 5; endmodule
