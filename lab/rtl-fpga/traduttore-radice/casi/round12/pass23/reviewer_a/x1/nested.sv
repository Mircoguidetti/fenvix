//# nested
typedef struct packed {logic [15:0] w; logic [15:0] s;} in_t; typedef struct packed {in_t [1:0] p; logic [7:0] n;} st;
module c #(parameter st Q = '0)(input [7:0] a, output [71:0] o); assign o = Q ^ a; endmodule
module t(input clk, input [7:0] a, output [71:0] o); localparam logic [7:0] X = 200, Y = 100; c #(.Q('{p: '{'{w: 1, s: 2}, '{w: X + Y, s: 3}}, n: 0})) u(a, o); endmodule
