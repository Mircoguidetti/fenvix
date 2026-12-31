//C q01 clk=2
// gather/scatter unit: N lanes, B banks, coalescing of lanes that want the same row, conflicts replayed
module q01 #(parameter N = 32, B = N/2, RW = 10, L = $clog2(B))(input clk, rst_n, input st, input [N-1:0] v, input [N-1:0][RW+L-1:0] a, input [N-1:0][31:0] d, input [B-1:0][31:0] q, output logic [B-1:0] en, output logic [B-1:0][RW-1:0] ra, output logic [N-1:0] g, output logic [N-1:0][31:0] o, output logic busy, output logic [B-1:0][31:0] wd);
  logic [N-1:0] p, gq; logic [N-1:0][RW+L-1:0] aq;
  always_comb begin en = '0; ra = '0; g = '0; wd = '0; for (int i = 0; i < N; i++) if (p[i]) begin if (!en[aq[i][L-1:0]]) begin en[aq[i][L-1:0]] = 1; ra[aq[i][L-1:0]] = aq[i][L +: RW]; wd[aq[i][L-1:0]] = d[i]; g[i] = 1; end else if (ra[aq[i][L-1:0]] == aq[i][L +: RW]) g[i] = 1; end end
  assign busy = |p;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin p <= '0; gq <= '0; end else begin gq <= g; if (st & ~busy) begin p <= v; aq <= a; end else p <= p & ~g; end
  always_ff @(posedge clk) for (int i = 0; i < N; i++) if (gq[i]) o[i] <= q[aq[i][L-1:0]];
endmodule
