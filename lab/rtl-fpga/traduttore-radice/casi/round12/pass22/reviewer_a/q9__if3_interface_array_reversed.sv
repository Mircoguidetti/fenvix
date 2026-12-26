// if3 interface array reversed
interface i_t; logic [7:0] x; endinterface
module d(i_t p[2], output [15:0] o); assign o = {p[0].x, p[1].x}; endmodule
module t(input [15:0] a, output [15:0] g, h); i_t i[1:0](); assign i[0].x = a[7:0]; assign i[1].x = a[15:8]; d u(i, g); assign h = a; endmodule
