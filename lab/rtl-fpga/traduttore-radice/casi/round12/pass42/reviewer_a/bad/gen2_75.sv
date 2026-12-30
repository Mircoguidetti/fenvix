module t(input clk, en, input [2:0] p, q, s, input [23:0] d, f, output logic [19:0] y, output logic [3:0] z, w);
typedef logic [3:0] e_t; 
 e_t m [5], n [5];
always_ff @(posedge clk) for (int i = 0; i < 5; i++) m[i] <= n[i];
always_comb begin for (int i = 0; i < 5; i++) begin if (s[0]) n[i][3:2] = m[i][3:2]; end n[s][0:0] = n[p][0:0] ^ d[13 +: 1]; n[p][3:3] = n[p][2:0] ^ d[14 +: 1]; z = 0; end
for (genvar i = 0; i < 5; i++) assign y[i*4 +: 4] = n[i];
assign w = m[s]; endmodule
