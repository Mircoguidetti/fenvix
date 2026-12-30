module t(input clk, en, input [2:0] p, q, s, input [23:0] d, f, output logic [19:0] y, output logic [3:0] z, w);
typedef logic [3:0] e_t; 
 e_t m [5], n [5];
function automatic logic [3:0] g(input logic [2:0] p, q, s, input logic [23:0] d, f, input logic en); e_t t [5]; for (int i = 0; i < 5; i++) begin t[i] = d[i +: 4]; end case (q) 0: return t[0]; 1: if (en) return t[p]; default: ; endcase if (p == q) begin t[q][2:0] = t[p][3:1] ^ d[14 +: 3]; end return t[s]; endfunction
always_ff @(posedge clk) for (int i = 0; i < 5; i++) m[i] <= n[i];
always_comb begin for (int i = 0; i < 5; i++) begin n[i][3:2] = d[14 +: 2]; end if (p[0]) begin n[q] = n[s] + f[13 +: 4]; end else begin n[s][0:0] = n[3][3:2] ^ d[14 +: 1]; end z = '0; if (s[0]) z = g(p, q, s, d, f, en);  end
for (genvar i = 0; i < 5; i++) assign y[i*4 +: 4] = n[i];
assign w = m[s]; endmodule
