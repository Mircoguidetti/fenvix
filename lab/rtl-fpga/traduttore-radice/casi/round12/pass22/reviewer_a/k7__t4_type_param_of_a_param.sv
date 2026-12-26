// t4 type param of a param
module c #(parameter type T = logic [3:0], parameter T P = 0)(input [7:0] a, output [7:0] o); assign o = a ^ P; endmodule
module m #(parameter type T = logic [3:0], parameter T V = 3)(input [7:0] a, output [7:0] o); c #(.T(T), .P(V + 1)) u(a, o); endmodule
module t(input [7:0] a, output [7:0] g, h); m u(a, g); assign h = a ^ 4; endmodule
