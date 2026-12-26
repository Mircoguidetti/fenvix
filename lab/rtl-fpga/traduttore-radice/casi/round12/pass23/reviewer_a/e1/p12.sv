//# p12
module t(input clk, input [7:0] a, output logic [31:0] o, p); typedef struct packed {logic [3:0] x; union packed {logic [7:0] b; struct packed {logic [3:0] h, l;} n;} u; int k;} s; s v; always_comb begin v = '{x: 4'h5, u: '{b: a}, default: 7}; v.u.n.l = ~v.u.n.h; end assign o = v.k + v.u, p = v[43:32]; endmodule
