// h10 param struct override partial with same default
package p; typedef struct packed {logic [7:0] w; logic [7:0] e;} cfg_t; endpackage
module c #(parameter p::cfg_t C = '{8'd3, 8'd4})(input [7:0] a, output [7:0] o); assign o = a + C.w - C.e; endmodule
module t(input [7:0] a, output [7:0] g, h); c #(.C('{e: 1, w: 9})) u(a, g); assign h = a + 8; endmodule
