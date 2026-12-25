primitive mx(o, a, b, s); output o; input a, b, s; table 0 ? 1 : 0; 1 ? 1 : 1; ? 0 0 : 0; ? 1 0 : 1; 0 0 x : 0; 1 1 x : 1; endtable endprimitive
module gates_udp(input clk, input [3:0] a, output [6:0] o); mx m(o[0], a[0], a[1], a[2]); nand #1 (o[1], a[0], a[1], a[2]); xnor (o[2], a[0], a[3]); bufif1 (o[3], a[0], a[1]); not (o[4], o[5], a[2]); notif0 (o[6], a[3], a[2]); endmodule
