// ps4 parameter integer
module sub #(parameter integer P = 0)(input [7:0] a, output [39:0] o); assign o = P; endmodule
module t(input [7:0] a, output [39:0] g, h); sub #(32'hffffffff) u(a, g); assign h = '1; endmodule
