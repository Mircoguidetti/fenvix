module subd #(parameter bit WIDE = 1, parameter int S = 1, O = 0)(input logic [15:0] v, input logic [2:0] i, output logic [7:0] y); always_comb begin y = '0; if (WIDE) y = v[i*S + O +: 8]; end endmodule
module subl #(parameter int L = 2, W = 8)(input logic [L*W-1:0] v, input logic [$clog2(L)-1:0] s, output logic [W-1:0] y); assign y = L == 1 ? v[W-1:0] : v[s*W +: W]; endmodule
module d1(input logic [15:0] v, input logic [2:0] i, output logic [7:0] y, z); subd #(1, 1, 0) a(v, i, y); subd #(0, 0, 12) b(v, i, z); endmodule
