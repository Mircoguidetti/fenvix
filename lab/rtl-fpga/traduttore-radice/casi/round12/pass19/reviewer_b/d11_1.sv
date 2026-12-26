
module kx(input .p(q[3:0]), input .r(q[7:4]), output .o({s, t})); wire [7:0] q; wire [3:0] s, t; assign s = q[3:0]; assign t = q[7:4]; endmodule
module t_xp(input clk, input [7:0] a, output [7:0] y1, e1); kx k(.p(a[3:0]), .r(a[7:4]), .o(y1)); assign e1 = {a[3:0], a[7:4]}; endmodule
