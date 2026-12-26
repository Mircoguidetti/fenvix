//# cat
module c #(parameter logic [31:0] Q = '0)(input [7:0] a, output [71:0] o); assign o = Q ^ a; endmodule
module t(input clk, input [7:0] a, output [71:0] o); localparam logic [7:0] X = 200, Y = 100; c #(.Q({16'(X + Y), 16'(X * Y)})) u(a, o); endmodule
