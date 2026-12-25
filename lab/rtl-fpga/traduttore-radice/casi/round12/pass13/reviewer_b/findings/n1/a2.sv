module a2(input clk, input [3:0] a, input e, output y, z, output [3:0] w, output [3:0] v); bufif1 g(y, a[0], e); notif0 h(z, a[1], e); assign w[1:0] = a[1:0]; a2s s(.a(a), .o(v)); endmodule
module a2s(input [3:0] a, output [3:0] o); assign o[0] = a[0]; endmodule
