module nfa #(parameter C=SIZE, S=32)(input logic clk, rst, input logic [C-1:0][7:0] ch, input logic [S-1:0][7:0] pat, input logic [S-1:0] any, star, output logic hit, output logic [S:0] st);
  logic [S:0] n; always_comb begin n = st; hit = 0; for (int i = 0; i < C; i++) begin automatic logic [S:0] m = '0; m[0] = 1; for (int s = 0; s < S; s++) begin if (n[s] && (any[s] || pat[s] == ch[i])) m[s+1] = 1; if (star[s] && n[s]) m[s] = 1; end for (int s = 0; s < S; s++) if (star[s] && m[s]) m[s+1] = 1; n = m; hit |= n[S]; end end
  always_ff @(posedge clk) if (rst) st <= 1; else st <= n;
endmodule
