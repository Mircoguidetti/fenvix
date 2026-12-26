// pz17 enum param
module sub #(parameter logic [1:0] M = 0)(input [7:0] a, output [15:0] o); typedef enum logic [1:0] {A,B,C} e; if (e'(M) == C) assign o = a; else assign o = 0; endmodule
module t(input [7:0] a, output [15:0] g, h); sub #(6) u(a, g); assign h = a; endmodule
