//# a
module c #(parameter logic [15:0] A [2] = '{0,0})(input [7:0] a, output [39:0] o); assign o = {A[0], A[1]} ^ a; endmodule
module t(input clk, input [7:0] a, output [39:0] o); localparam logic [7:0] X = 200, Y = 100; c #(.A('{X + Y, 1})) u(a, o); endmodule
