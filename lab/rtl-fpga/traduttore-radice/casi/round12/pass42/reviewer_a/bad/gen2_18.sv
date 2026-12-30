module t(input clk, en, input [0:0] p, q, s, input [23:0] d, f, output logic [11:0] y, output logic [5:0] z, w);
typedef struct packed {logic a; logic [3:0] b; logic c;} e_t; 
 e_t m [2], n [2];
always_ff @(posedge clk) for (int i = 0; i < 2; i++) m[i] <= n[i];
always_comb begin for (int i = 0; i < 2; i++) begin if (p[0]) n[i].b = d[7 +: 4]; else n[i].b = f[11 +: 4]; if (f[1]) n[i].c = d[8 +: 1]; else n[i].c = d[6 +: 1]; end n[s] = n[p] + d[2 +: 6]; z = 0; end
for (genvar i = 0; i < 2; i++) assign y[i*6 +: 6] = n[i];
assign w = m[s]; endmodule
