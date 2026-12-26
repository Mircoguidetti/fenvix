//# typed
typedef struct packed {logic [15:0] w; logic [15:0] s;} st;
module c #(parameter st Q = '0)(input [7:0] a, output [71:0] o); assign o = Q ^ a; endmodule
module t(input clk, input [7:0] a, output [71:0] o); localparam logic [7:0] X = 200, Y = 100; c #(.Q(st'{w: X + Y, s: 1})) u(a, o); endmodule
