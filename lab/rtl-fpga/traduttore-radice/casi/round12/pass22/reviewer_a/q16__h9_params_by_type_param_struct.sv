// h9 params by type param struct
package p; typedef struct packed {int w; logic e;} cfg_t; localparam cfg_t C0 = '{w: 3, e: 1}; localparam cfg_t C1 = '{w: 5, default: 0}; endpackage
module c #(parameter p::cfg_t C = p::C0)(input [7:0] a, output [7:0] o); wire [C.w-1:0] x = a; if (C.e) assign o = x; else assign o = ~x; endmodule
module t(input [7:0] a, output [7:0] g, h, g1, h1); c u(a, g); assign h = a[2:0]; c #(.C(p::C1)) v(a, g1); assign h1 = {3'h7, ~a[4:0]}; endmodule
