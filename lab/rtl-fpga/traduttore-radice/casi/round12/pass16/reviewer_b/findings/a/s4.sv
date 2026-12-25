module t_n1(input [7:0] a, b, input ci, output logic [7:0] s, output logic co); logic [8:0] c; always_comb begin c[0] = ci; for (int i = 0; i < 8; i++) begin s[i] = a[i] ^ b[i] ^ c[i]; c[i+1] = a[i] & b[i] | c[i] & (a[i] ^ b[i]); end co = c[8]; end endmodule
module t_n2(input [15:0] v, output logic [15:0] y); logic [3:0] m [4]; always_comb begin y = 0; for (int i = 0; i < 4; i++) m[i] = v[i*4 +: 4]; for (int i = 0; i < 4; i++) y = y ^ (16'(m[i]) << i); end endmodule
module t_n3(input [15:0] v, input [1:0] s, output logic [3:0] y); logic [3:0] m [4]; always_comb begin {m[3], m[2], m[1], m[0]} = v; y = m[s]; end endmodule
module t_n4(input [15:0] v, output logic [4:0] n); logic [4:0] t [5][16]; always_comb begin for (int i = 0; i < 16; i++) t[0][i] = v[i]; for (int l = 1; l < 5; l++) for (int i = 0; i < (16 >> l); i++) t[l][i] = t[l-1][2*i] + t[l-1][2*i+1]; n = t[4][0]; end endmodule
module t_n5(input [7:0] v, input [2:0] s, output logic [7:0] y); logic [7:0] st [4]; always_comb begin st[0] = v; for (int i = 0; i < 3; i++) st[i+1] = s[i] ? st[i] << (1 << i) : st[i]; y = st[3]; end endmodule
module t_n6(input [15:0] v, output logic [3:0] y); typedef struct packed {logic [7:0] h, l;} p; p x; always_comb begin x.h = v[15:8]; x.l = v[7:0]; y = x.h[3:0] + x.l[7:4]; x = x + 1; y = y + x.l[3:0]; end endmodule
module t_n7(input [7:0] v, input [2:0] i, output logic [7:0] y); logic [7:0] m [8]; always_comb begin m = '{default: '0}; m[i] = v; y = m[3] ^ m[i]; end endmodule
module t_n8(input [7:0] v, input [1:0] i, output logic [7:0] y); logic [7:0] m [2]; always_comb begin m[0] = v; m[1] = ~v; if (i[0]) m[i[1]] = 5; y = m[0] + m[1]; end endmodule
module t_n9(input clk, input [7:0] d, output logic [7:0] y); logic [7:0] n; always @* n <= y + d; always @(posedge clk) y <= n; endmodule
