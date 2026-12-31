//C i02 clk=2
// sparse matrix engine: CSR merge of two index streams by intersection, bitmask matching all to all, prefix, dispatch of up to 4 pairs
module i02 #(parameter N = 32, IW = 12, D = 4)(input clk, input [N-1:0][IW-1:0] ia, ib, input [N-1:0] va, vb, input signed [N-1:0][7:0] da, db, output logic signed [D-1:0][15:0] pr, output logic [D-1:0] pv, output logic [$clog2(N):0] n, output logic [N-1:0] ov, output logic signed [23:0] s);
  logic [N-1:0][N-1:0] eq; logic [N-1:0] m; logic [N-1:0][$clog2(N)-1:0] ix; logic [$clog2(N):0] c; logic signed [D-1:0][7:0] x, y; logic [D-1:0] v;
  always_comb begin
    for (int i = 0; i < N; i++) for (int j = 0; j < N; j++) eq[i][j] = va[i] & vb[j] & (ia[i] == ib[j]);
    for (int i = 0; i < N; i++) begin m[i] = |eq[i]; ix[i] = '0; for (int j = N-1; j >= 0; j--) if (eq[i][j]) ix[i] = $clog2(N)'(j); end
    c = '0; x = '0; y = '0; v = '0; ov = '0;
    for (int i = 0; i < N; i++) if (m[i]) begin if (c < D) begin x[c[$clog2(D)-1:0]] = da[i]; y[c[$clog2(D)-1:0]] = db[ix[i]]; v[c[$clog2(D)-1:0]] = 1; end else ov[i] = 1; c++; end
  end
  logic signed [23:0] t; always_comb begin t = '0; foreach (pr[i]) if (pv[i]) t += 24'($signed(pr[i])); end
  always_ff @(posedge clk) begin pv <= v; n <= c; foreach (x[i]) pr[i] <= $signed(x[i]) * $signed(y[i]); s <= s + t; end
endmodule
