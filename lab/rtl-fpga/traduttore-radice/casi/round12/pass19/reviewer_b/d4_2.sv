
module kid3(output signed [3:0] o, input [3:0] i); assign o = i; endmodule
module t_vararr(input clk, input [15:0] a, output [15:0] y1, e1); kid3 k[0:3] (.o(y1), .i(a)); assign e1 = a; endmodule
