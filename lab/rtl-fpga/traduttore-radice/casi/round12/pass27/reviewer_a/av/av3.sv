module d #(int W = 4)(input [7:0] v, output [2:0] y); assign y = v[W / 2 +: 3]; endmodule
module av3(input clk, input [7:0] a, output [2:0] p, q); d #(14) u(a, p); d #(6) w(a, q); endmodule
