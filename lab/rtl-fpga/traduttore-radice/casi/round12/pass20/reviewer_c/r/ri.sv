package k; typedef struct packed {logic [7:0] b, s;} st; localparam st S = '{b: 200, s: 100}; endpackage
module c #(parameter logic [15:0] P = 0)(output [15:0] o); assign o = P; endmodule
module t_ri(input clk, input a, output [15:0] o); c #(.P(k::S.b + k::S.s)) u(o); endmodule
