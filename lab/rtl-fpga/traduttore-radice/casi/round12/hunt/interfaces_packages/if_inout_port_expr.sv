interface dif; logic [7:0] bus; logic [1:0] sel; logic [3:0] l, h; assign bus = {h, l}; modport a(input sel, output .lo(l)); modport b(input sel, output .hi(h)); endinterface
module da(dif.a p); assign p.lo = {2{p.sel}}; endmodule module db(dif.b p); assign p.hi = ~{2{p.sel}}; endmodule
module if_inout_port_expr(input clk, input [1:0] s, output [7:0] o); dif d(); assign d.sel = s; da x(d); db y(d); assign o = d.bus; endmodule
