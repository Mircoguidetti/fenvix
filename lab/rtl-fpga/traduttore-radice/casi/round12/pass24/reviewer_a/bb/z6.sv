module sub #(parameter A = 8, parameter B = A * 2, parameter C = $clog2(B))(input [A-1:0] i, output [B-1:0] o, output [7:0] c); assign o = {i, i}; assign c = C; endmodule
module z6(input clk, input [7:0] d, output [15:0] o, output [11:0] p, output e1, e2); wire [7:0] c, k; sub #(.A(8)) u(d, o, c); sub #(6) v(d[5:0], p, k); assign e1 = c != 4; assign e2 = k != 4; endmodule
