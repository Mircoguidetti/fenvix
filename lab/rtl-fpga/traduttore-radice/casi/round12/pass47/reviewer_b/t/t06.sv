// tlb 64 entries fully associative with masks, plru tree, invalidate by asid; written with a struct array and functions
module t06 #(parameter N = 64) (input logic clk, rst, input logic [1:0][26:0] va, input logic [8:0] asid, input logic fv, input logic [26:0] fva, input logic [43:0] fpa, input logic [1:0] fsz, input logic inv, output logic [1:0] hit, output logic [1:0][43:0] pa);
  typedef struct packed {logic v, g; logic [1:0] sz; logic [8:0] as; logic [26:0] va; logic [43:0] pa;} e_t; e_t t [N]; logic [N-2:0] pl; logic [1:0][N-1:0] mt; logic [$clog2(N)-1:0] vic;
  function automatic logic m(e_t e, logic [26:0] x, logic [8:0] a); m = e.v && (e.g || e.as == a) && e.va[26:18] == x[26:18] && (e.sz == 2 || e.va[17:9] == x[17:9]) && (e.sz != 0 || e.va[8:0] == x[8:0]); endfunction
  always_comb for (int p = 0; p < 2; p++) begin pa[p] = '0; for (int i = 0; i < N; i++) begin mt[p][i] = m(t[i], va[p], asid); if (mt[p][i]) pa[p] |= t[i].sz == 0 ? t[i].pa : t[i].sz == 1 ? {t[i].pa[43:9], va[p][8:0]} : {t[i].pa[43:18], va[p][17:0]}; end hit[p] = |mt[p]; end
  always_comb begin int n; n = 0; vic = '0; for (int l = 0; l < $clog2(N); l++) begin vic = {vic[$clog2(N)-2:0], pl[n]}; n = 2 * n + 1 + int'(pl[n]); end end
  always_ff @(posedge clk) begin for (int p = 0; p < 2; p++) for (int i = 0; i < N; i++) if (mt[p][i]) begin automatic int n = 0; for (int l = $clog2(N) - 1; l >= 0; l--) begin pl[n] <= ~i[l]; n = 2 * n + 1 + i[l]; end end
    if (fv) t[vic] <= '{1'b1, fpa[0], fsz, asid, fva, fpa}; if (inv) foreach (t[i]) if (t[i].as == asid && !t[i].g) t[i].v <= 0; if (rst) begin pl <= '0; foreach (t[i]) t[i].v <= 0; end end
endmodule
