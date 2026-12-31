//C j01 clk=2
// free list: W registers a cycle out of N, found one after the other in the same block, and freed; rename map with bypass inside of the group
module j01 #(parameter N = 128, W = 6, A = 32, L = $clog2(N))(input clk, rst_n, input [W-1:0] rq, input [W-1:0][4:0] rd, r1, r2, input [W-1:0] fv, input [W-1:0][L-1:0] fr, output logic [W-1:0] ok, output logic [W-1:0][L-1:0] pd, p1, p2, od, output logic [L:0] cnt);
  logic [N-1:0] fl, n; logic [L-1:0] map [A], nm [A];
  always_comb begin
    n = fl; ok = '0; pd = '0; for (int i = 0; i < A; i++) nm[i] = map[i];
    for (int w = 0; w < W; w++) begin
      p1[w] = nm[r1[w]]; p2[w] = nm[r2[w]]; od[w] = nm[rd[w]];
      if (rq[w]) begin for (int k = 0; k < N; k++) if (n[k]) begin pd[w] = L'(k); ok[w] = 1; n[k] = 0; break; end if (ok[w]) nm[rd[w]] = pd[w]; end
    end
    for (int w = 0; w < W; w++) if (fv[w]) n[fr[w]] = 1;
    cnt = '0; for (int k = 0; k < N; k++) cnt += (L+1)'(fl[k]);
  end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin for (int k = 0; k < N; k++) fl[k] <= k >= A; for (int i = 0; i < A; i++) map[i] <= L'(i); end else begin fl <= n; for (int i = 0; i < A; i++) map[i] <= nm[i]; end
endmodule
