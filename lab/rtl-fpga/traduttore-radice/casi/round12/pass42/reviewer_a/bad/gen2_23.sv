module t(input clk, en, input [2:0] p, q, s, input [23:0] d, f, output logic [39:0] y, output logic [7:0] z, w);
typedef struct packed {logic a; logic [5:0] b; logic c;} e_t; 
 e_t m [5], n [5];
always_ff @(posedge clk) for (int i = 0; i < 5; i++) m[i] <= n[i];
always_comb begin for (int i = 0; i < 5; i++) begin if (i == p) n[i].c = f[4 +: 1]; n[i].b = d[10 +: 6]; n[i].a = d[1 +: 1]; end if (p == q) begin n[q].b = n[p].c ^ f[6 +: 6]; end else begin n[q].c = n[2].c ^ f[7 +: 1]; end z = 0; end
for (genvar i = 0; i < 5; i++) assign y[i*8 +: 8] = n[i];
assign w = m[s]; endmodule
