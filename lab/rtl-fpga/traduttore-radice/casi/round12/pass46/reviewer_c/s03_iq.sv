module s03 #(parameter E = 64, W = 4, T = 7) (input logic clk, rst_n, input logic [1:0] dv, input logic [1:0][1:0][T-1:0] ds, input logic [1:0][1:0] dr, input logic [1:0][T-1:0] dd, input logic [W-1:0] wv, input logic [W-1:0][T-1:0] wt, output logic [1:0] iv, output logic [1:0][$clog2(E)-1:0] ii, output logic [1:0][T-1:0] id, output logic full);
  typedef struct packed { logic v; logic [1:0] r; logic [1:0][T-1:0] s; logic [T-1:0] d; } e_t; e_t [E-1:0] q, n; logic [E-1:0][E-1:0] age, an; logic [E-1:0] rdy, sel [2], fr; logic [1:0][$clog2(E)-1:0] fi; logic [1:0] fv;
  always_comb begin for (int i = 0; i < E; i++) begin rdy[i] = q[i].v & (&q[i].r); fr[i] = ~q[i].v; end
    for (int i = 0; i < E; i++) sel[0][i] = rdy[i] & ~|(rdy & age[i]); for (int i = 0; i < E; i++) sel[1][i] = rdy[i] & ~sel[0][i] & ~|(rdy & ~sel[0] & age[i]);
    fi = '0; fv = '0; for (int i = E - 1; i >= 0; i--) if (fr[i]) begin fi[0] = i; fv[0] = 1; end for (int i = 0; i < E; i++) if (fr[i] && i != fi[0]) begin fi[1] = i; fv[1] = 1; end
    for (int k = 0; k < 2; k++) begin iv[k] = |sel[k]; ii[k] = '0; id[k] = '0; for (int i = 0; i < E; i++) if (sel[k][i]) begin ii[k] |= i; id[k] |= q[i].d; end end
    n = q; an = age; for (int k = 0; k < 2; k++) if (iv[k]) n[ii[k]].v = 0;
    for (int k = 0; k < 2; k++) if (dv[k] && fv[k]) begin n[fi[k]] = '{v: 1, r: dr[k], s: ds[k], d: dd[k]}; for (int i = 0; i < E; i++) begin an[i][fi[k]] = 0; an[fi[k]][i] = n[i].v && i != fi[k]; end end
    for (int i = 0; i < E; i++) for (int w = 0; w < W; w++) for (int s = 0; s < 2; s++) if (wv[w] && n[i].s[s] == wt[w]) n[i].r[s] = 1; end
  assign full = ~&fv; always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin q <= '0; age <= '0; end else begin q <= n; age <= an; end
endmodule
