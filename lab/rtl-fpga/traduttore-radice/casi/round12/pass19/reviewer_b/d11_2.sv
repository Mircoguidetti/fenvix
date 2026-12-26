
module kx({a, b}, .c(d), e); input [3:0] a, b; input d; output [7:0] e; assign e = d ? {a, b} : {b, a}; endmodule
module t_xp2(input clk, input [7:0] a, input c, output [7:0] y1, e1); kx k(a, c, y1); assign e1 = c ? a : {a[3:0], a[7:4]}; endmodule
