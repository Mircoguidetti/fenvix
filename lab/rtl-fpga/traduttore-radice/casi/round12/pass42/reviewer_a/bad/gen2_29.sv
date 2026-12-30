module t(input clk, en, input [1:0] p, q, s, input [23:0] d, f, output logic [11:0] y, output logic [3:0] z, w);
typedef struct packed {logic a; logic [1:0] b; logic c;} e_t; 
 e_t m [3], n [3];
always_ff @(posedge clk) for (int i = 0; i < 3; i++) m[i] <= n[i];
always_comb begin for (int i = 0; i < 3; i++) begin n[i].c = f[5 +: 1]; if (p == q) n[i].a = m[i].a; else n[i].a = d[12 +: 1]; end if (f[1]) begin n[q].b = n[p].a ^ d[1 +: 2]; end if (f[1]) begin n[s] = n[0] + f[8 +: 4]; end z = 0; end
for (genvar i = 0; i < 3; i++) assign y[i*4 +: 4] = n[i];
assign w = m[s]; endmodule
