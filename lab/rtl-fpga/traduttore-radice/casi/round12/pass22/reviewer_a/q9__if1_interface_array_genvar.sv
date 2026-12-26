// if1 interface array genvar
interface i_t; logic [7:0] x; modport m(output x); modport s(input x); endinterface
module d(i_t.m p, input [7:0] a); assign p.x = a; endmodule
module t(input [31:0] a, output [7:0] g, h); i_t i[4](); for (genvar k = 0; k < 4; k++) begin d u(i[k], a[8*k +: 8]); end assign g = i[0].x - i[3].x; assign h = a[7:0] - a[31:24]; endmodule
