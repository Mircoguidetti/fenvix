interface gif; logic [3:0] a, y; modport t(input a, output y); endinterface
module gen_u(interface p); assign p.y = p.a + 3; endmodule
module if_generic(input clk, input [3:0] a, output [3:0] y); gif g(); assign g.a = a; gen_u u(g.t); assign y = g.y; endmodule
