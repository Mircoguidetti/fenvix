module t(input clk, en, input [0:0] p, q, s, input [23:0] d, f, output logic [15:0] y, output logic [7:0] z, w);
typedef struct packed {logic a; logic [5:0] b; logic c;} e_t; 
 e_t m [2], n [2];
always_ff @(posedge clk) for (int i = 0; i < 2; i++) m[i] <= n[i];
always_comb begin for (int i = 0; i < 2; i++) begin n[i].c = f[3 +: 1]; n[i].a = d[1 +: 1]; end n[p] = n[s] + d[9 +: 8]; n[p].b = n[q].b ^ d[12 +: 6]; if (en) begin n[p] = n[q] + f[1 +: 8]; end else begin n[q] = n[q] + f[11 +: 8]; end z = 0; end
for (genvar i = 0; i < 2; i++) assign y[i*8 +: 8] = n[i];
assign w = m[s]; endmodule
