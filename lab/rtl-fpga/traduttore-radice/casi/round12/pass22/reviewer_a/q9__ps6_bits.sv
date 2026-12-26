// ps6 bits
module sub #(parameter P = 0)(input [7:0] a, output [39:0] o); assign o = $bits(P) + ~P; endmodule
module t(input [7:0] a, output [39:0] g, h); sub #(3'd5) u(a, g); assign h = 40'd3 + ~40'd5; endmodule
