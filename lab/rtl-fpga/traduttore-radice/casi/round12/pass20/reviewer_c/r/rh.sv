module c #(parameter logic [15:0] P = 0)(output [15:0] o); assign o = P; endmodule
module t_rh(input clk, input a, output [15:0] o); typedef struct packed {logic [7:0] b, s;} st; localparam st S = '{b: 200, s: 100}; c #(.P(S.b + S.s)) u(o); endmodule
