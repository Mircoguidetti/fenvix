module n4 #(parameter int N = 16, parameter int DW = 3, localparam type val_t = logic [DW-1:0], localparam type vec_t = val_t [N-1:0]) (input logic clk, input vec_t cv, output vec_t cp);
  typedef logic [$clog2(N+1)-1:0] c_t;
  vec_t st [$clog2(N)+1]; c_t [N-1:0] mv [$clog2(N)+1];
  logic [N-1:0] nzc; always_comb foreach (nzc[i]) nzc[i] = |cv[i];
  always_comb begin automatic c_t z = '0; foreach (st[s]) begin st[s] = '0; mv[s] = '0; end
    for (int i = 0; i < N; i++) begin st[0][i] = nzc[i] ? cv[i] : '0; mv[0][i] = nzc[i] ? z : '0; if (!nzc[i]) z++; end
    for (int s = 0; s < $clog2(N); s++) for (int i = 0; i < N; i++) begin
      if (mv[s][i][s]) begin st[s+1][i - (1 << s)] |= st[s][i]; mv[s+1][i - (1 << s)] |= mv[s][i]; end
      else begin st[s+1][i] |= st[s][i]; mv[s+1][i] |= mv[s][i]; end end end
  always_ff @(posedge clk) cp <= st[$clog2(N)];
endmodule
