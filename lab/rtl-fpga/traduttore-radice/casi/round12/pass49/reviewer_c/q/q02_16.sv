//C q02 clk=2
// dispatch: W instructions to P ports by class, the least loaded one, counters read again in the same block
module q02 #(parameter W = 8, P = 16, C = 5)(input clk, rst_n, input [W-1:0] v, input [W-1:0][P-1:0] can, input [P-1:0] dn, output logic [W-1:0] ok, output logic [W-1:0][$clog2(P)-1:0] pt, output logic [P-1:0][C-1:0] ld);
  logic [P-1:0][C-1:0] n; logic [C-1:0] b; logic f; logic [$clog2(P)-1:0] k;
  always_comb begin n = ld; ok = '0; pt = '0; for (int p = 0; p < P; p++) if (dn[p] && n[p] != 0) n[p]--; for (int i = 0; i < W; i++) begin f = 0; b = '1; k = '0; for (int p = 0; p < P; p++) if (can[i][p] && n[p] < b) begin f = 1; b = n[p]; k = $clog2(P)'(p); end if (v[i] && f) begin ok[i] = 1; pt[i] = k; n[k]++; end end end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) ld <= '0; else ld <= n;
endmodule
