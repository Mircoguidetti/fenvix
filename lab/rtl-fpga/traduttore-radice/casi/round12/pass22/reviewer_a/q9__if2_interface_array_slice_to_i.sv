// if2 interface array slice to instance array
interface i_t; logic [7:0] x; endinterface
module d(i_t p, input [7:0] a); assign p.x = a; endmodule
module t(input [15:0] a, output [15:0] g, h); i_t i[1:0](); d u[0:1](i, a); assign g = {i[1].x, i[0].x}; assign h = a; endmodule
