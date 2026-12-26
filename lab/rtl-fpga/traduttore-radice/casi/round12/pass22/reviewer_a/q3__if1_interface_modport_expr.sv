// if1 interface modport expr
interface i_t; logic [7:0] x; modport m(input .y(x[3:0]), input x); endinterface
module sub(i_t.m p, output [7:0] o); assign o = p.y; endmodule
module t(input [7:0] a, output [7:0] g, h); i_t i(); assign i.x = a; sub u(i, g); assign h = a[3:0]; endmodule
