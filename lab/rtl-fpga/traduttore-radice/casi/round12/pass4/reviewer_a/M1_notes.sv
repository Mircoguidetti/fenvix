module g2b(input [7:0] g, output logic [7:0] b); always_comb begin b[7] = g[7]; for (int i = 6; i >= 0; i--) b[i] = b[i+1] ^ g[i]; end endmodule
module ripple(input [7:0] a, b, input ci, output logic [7:0] s, output co); logic [8:0] c; always_comb begin c[0] = ci; for (int i = 0; i < 8; i++) begin s[i] = a[i] ^ b[i] ^ c[i]; c[i+1] = (a[i] & b[i]) | (c[i] & (a[i] ^ b[i])); end end assign co = c[8]; endmodule
module arb(input [7:0] r, output logic [7:0] g); logic [7:0] m; always_comb begin m[0] = 1'b0; for (int i = 1; i < 8; i++) m[i] = m[i-1] | r[i-1]; g = r & ~m; end endmodule
module csa(input [3:0][7:0] x, output logic [7:0] y); logic [3:0][7:0] p; always_comb begin p[0] = x[0]; for (int i = 1; i < 4; i++) p[i] = p[i-1] + x[i]; y = p[3]; end endmodule
module fld(input [7:0] a, b, output logic [7:0] y); typedef struct packed {logic [3:0] h; logic v; logic [2:0] l;} s; s t; always_comb begin t.v = a[0]; t.l = a[3:1]; if (t.v) t.h = 4'(t.l) + b[3:0]; else t.h = b[7:4]; y = t; end endmodule
module unr(input [7:0] g, output logic [7:0] b); always_comb begin b[7] = g[7]; b[6] = b[7] ^ g[6]; b[5] = b[6] ^ g[5]; b[4:0] = g[4:0]; end endmodule
module arr(input [7:0] g, output logic [7:0] y); logic [7:0] t [0:7]; always_comb begin t[0] = g; for (int i = 1; i < 8; i++) t[i] = t[i-1] ^ (g >> i); y = t[7]; end endmodule
module g2bf(input [7:0] g, output [7:0] b); function automatic [7:0] f(input [7:0] g); f[7] = g[7]; for (int i = 6; i >= 0; i--) f[i] = f[i+1] ^ g[i]; endfunction assign b = f(g); endmodule
module g2bg(input [7:0] g, output [7:0] b); assign b[7] = g[7]; for (genvar i = 6; i >= 0; i--) assign b[i] = b[i+1] ^ g[i]; endmodule
