module w2 #(parameter N = 64)(input clk, input [N-1:0] v, input [N-1:0][15:0] d, input [N-1:0][7:0] k, output logic [N-1:0][15:0] q, output logic [N-1:0] h);
 typedef struct packed {logic v; logic [7:0] k; logic [15:0] d;} e_t; e_t [N-1:0] s [2]; // reduce-by-key in place
 always_comb begin for (int i = 0; i < N; i++) begin s[0][i] = '{v: v[i], k: k[i], d: d[i]}; s[1][i] = '0; end
  for (int i = 1; i < N; i++) if (s[0][i].v && s[0][i-1].v && s[0][i].k == s[0][i-1].k) begin s[0][i].d = s[0][i].d + s[0][i-1].d; s[0][i-1].v = 0; end
  for (int i = 0; i < N; i++) if (s[0][i].v) s[1][N-1-i] = s[0][i]; end
 always_ff @(posedge clk) for (int i = 0; i < N; i++) begin q[i] <= s[1][i].d; h[i] <= s[1][i].v; end
endmodule
