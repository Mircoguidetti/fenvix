// tp3 bits(T)
module sub #(type T = logic, int W = $bits(T))(input [7:0] a, output [15:0] o); assign o = W + a; endmodule
module t(input [7:0] a, output [15:0] g, h); typedef struct packed {logic [3:0] a; logic [2:0] b;} s_t; sub #(.T(s_t)) u(a, g); assign h = 16'(a) + 7; endmodule
