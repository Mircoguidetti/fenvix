// tp2 type param value
module sub #(type T = logic [3:0], parameter T V = 5)(input [7:0] a, output [15:0] o); assign o = V + a; endmodule
module t(input [7:0] a, output [15:0] g, h, g1, h1); sub #(.T(logic [2:0]), .V(9)) u(a, g); assign h = 16'(a) + 1; sub #(.V(-1)) v(a, g1); assign h1 = 16'(a) + 15; endmodule
