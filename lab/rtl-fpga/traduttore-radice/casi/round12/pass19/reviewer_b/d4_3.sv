
module kid3(output signed [3:0] o, input [3:0] i); assign o = i; endmodule
module t_vararr2(input clk, input [15:0] a, output [15:0] y1, e1); wire [3:0] p [3:0]; wire [3:0] q [0:3]; assign {p[3], p[2], p[1], p[0]} = a; kid3 k[3:0] (.o(q), .i(p)); assign y1 = {q[0], q[1], q[2], q[3]}; assign e1 = a; endmodule
