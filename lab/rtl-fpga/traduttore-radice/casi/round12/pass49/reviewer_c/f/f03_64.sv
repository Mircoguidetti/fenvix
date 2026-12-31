//C f03 clk=2
// CAM / TLB / cache tags: N entries fully associative, ternary masks, pseudo LRU tree, 4 lookups
module f03 #(parameter N = 64, T = 40, P = 4)(input clk, rst_n, input [P-1:0] lv, input [P-1:0][T-1:0] lk, output logic [P-1:0] hit, output logic [P-1:0][$clog2(N)-1:0] idx, output logic [P-1:0][63:0] dat, input fv, input [T-1:0] ft, fm, input [63:0] fd, input inv, input [T-1:0] it);
  logic [N-2:0] pl; logic [$clog2(N)-1:0] vic; logic [P-1:0][N-1:0] mh;
  logic v [N]; logic [T-1:0] tg [N], mk [N]; logic [63:0] da [N];
  always_comb begin
    for (int p = 0; p < P; p++) begin idx[p] = '0; dat[p] = '0; for (int i = 0; i < N; i++) begin mh[p][i] = v[i] && ((tg[i] ^ lk[p]) & mk[i]) == 0; if (mh[p][i]) begin idx[p] |= $clog2(N)'(i); dat[p] |= da[i]; end end hit[p] = lv[p] & |mh[p]; end
    begin int n; n = 0; for (int l = $clog2(N)-1; l >= 0; l--) begin vic[l] = pl[n]; n = 2*n + 1 + int'(pl[n]); end end
  end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin pl <= '0; for (int i = 0; i < N; i++) v[i] <= 0; end else begin
    if (inv) for (int i = 0; i < N; i++) if (((tg[i] ^ it) & mk[i]) == 0) v[i] <= 0;
    if (fv) begin v[vic] <= 1; tg[vic] <= ft; mk[vic] <= fm; da[vic] <= fd; end
    for (int p = 0; p < P; p++) if (hit[p]) begin automatic int n = 0; for (int l = $clog2(N)-1; l >= 0; l--) begin pl[n] <= ~idx[p][l]; n = 2*n + 1 + int'(idx[p][l]); end end
  end
endmodule
