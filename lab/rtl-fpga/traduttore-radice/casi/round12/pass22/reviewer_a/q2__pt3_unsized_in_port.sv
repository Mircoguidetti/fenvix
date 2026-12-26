// pt3 unsized in port
module sub(input [39:0] p, output [39:0] o); assign o = p; endmodule
module t(input signed [7:0] a, output [39:0] g, h, g1, h1); sub u(-1, g); assign h = '1; sub v(a + 1, g1); assign h1 = 40'(a) + 1; endmodule
