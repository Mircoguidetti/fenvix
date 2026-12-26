//# q
typedef struct packed {logic [15:0] w; logic signed [15:0] s; logic [7:0] n;} st;
module c #(parameter st Q = '0)(input [7:0] a, output [39:0] o); assign o = Q ^ a; endmodule
module t(input clk, input [7:0] a, output [39:0] o); localparam logic [7:0] X = 200, Y = 100; c #(.Q('{w: X + Y, s: 0, n: 0})) u(a, o); endmodule
