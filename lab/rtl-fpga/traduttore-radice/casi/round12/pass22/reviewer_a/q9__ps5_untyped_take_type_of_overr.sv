// ps5 untyped take type of override wide
module sub #(parameter P = 0)(input [7:0] a, output [39:0] o); assign o = {P, 1'b1}; endmodule
module t(input [7:0] a, output [39:0] g, h, g1, h1); sub #(3'd5) u(a, g); assign h = 40'hb; sub #(36'h9) v(a, g1); assign h1 = 40'h13; endmodule
