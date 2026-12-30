module b1(input logic [3:0] x, u, y, input logic [15:0] s, output logic [15:0] v); always_comb begin v = s; v[3'(u ^ x) +: 2] = y[1:0]; end endmodule
module b2(input logic signed [3:0] x, input logic [3:0] u, y, input logic [15:0] s, output logic [15:0] v); always_comb begin v = s; v[3'(u ^ x) +: 2] = y[1:0]; end endmodule
module b3(input logic [3:0] y, input logic [15:0] s, output logic [15:0] v); always_comb begin v = s; for (int i=0;i<4;i++) v[3'(i*2) +: 2] = y[1:0]; end endmodule
module b4(input logic [3:0] y, input logic [15:0] s, output logic [15:0] v); always_comb begin v = s; for (int i=0;i<4;i++) v[4'(i ^ 1) +: 2] = y[1:0]; end endmodule
module b5(input logic [3:0] y, input logic [3:0] b, input logic [15:0] s, output logic [15:0] v); always_comb begin v = s; for (int i=0;i<4;i++) if (b[i]) v[4'(i + 1)] = y[1]; end endmodule
