module c #(parameter logic [15:0] P = 0)(output [15:0] o); assign o = P; endmodule
module t_rj(input clk, input a, output [15:0] o); typedef enum logic [7:0] {X = 200, Y = 100} e; c #(.P(X + Y)) u(o); endmodule
