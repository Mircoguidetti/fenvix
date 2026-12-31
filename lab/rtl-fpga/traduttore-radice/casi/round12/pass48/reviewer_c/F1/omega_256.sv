module t #(parameter N = 256, W = 16, L = $clog2(N)) (input logic clk, input logic [N-1:0][W-1:0] d, input logic [N-1:0] v, input logic [N-1:0][L-1:0] tg, output logic [N-1:0][W-1:0] oq, output logic [N-1:0] ov, coll);
  typedef struct packed { logic v; logic [L-1:0] t; logic [W-1:0] d; } p_t; p_t [N-1:0] st [L+1]; logic [N-1:0] c [L];
  always_comb begin for (int i = 0; i < N; i++) st[0][i] = '{v[i], tg[i], d[i]};
    for (int s = 0; s < L; s++) begin automatic p_t [N-1:0] sh; c[s] = '0; for (int i = 0; i < N; i++) sh[((i << 1) | (i >> (L-1))) & (N-1)] = st[s][i];
      for (int k = 0; k < N; k += 2) begin automatic logic b0 = sh[k].t[L-1-s], b1 = sh[k+1].t[L-1-s]; st[s+1][k] = '0; st[s+1][k+1] = '0;
        if (sh[k].v) st[s+1][k + 32'(b0)] = sh[k]; if (sh[k+1].v) if (sh[k].v && b0 == b1) c[s][k+1] = 1'b1; else st[s+1][k + 32'(b1)] = sh[k+1]; end end end
  always_ff @(posedge clk) begin coll <= '0; for (int s = 0; s < L; s++) if (c[s] != 0) coll <= c[s]; for (int i = 0; i < N; i++) begin ov[i] <= st[L][i].v; oq[i] <= st[L][i].d; end end
endmodule
