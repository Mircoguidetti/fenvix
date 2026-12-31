// tlb / cam 64 entries, plru tree, with invalidation by asid
module t #(E=64)(input logic clk, rst, input logic lk, input logic [26:0] vpn, input logic [7:0] as, output logic hit, output logic [19:0] ppn, input logic fl, fa, wr, input logic [26:0] wv, input logic [19:0] wp, input logic wg);
  typedef struct packed {logic v, g; logic [7:0] as; logic [26:0] vpn; logic [19:0] ppn;} e_t; e_t e [E]; logic [E-1:0] m; logic [E-2:0] pl, pn; logic [5:0] vi, hi; 
  for (genvar i = 0; i < E; i++) assign m[i] = e[i].v && e[i].vpn == vpn && (e[i].g || e[i].as == as);
  always_comb begin hit = |m; ppn = 0; hi = 0; for (int i = 0; i < E; i++) if (m[i]) begin ppn |= e[i].ppn; hi |= 6'(i); end end
  always_comb begin automatic int n = 0; vi = 0; for (int l = 0; l < 6; l++) begin vi[5-l] = pl[n]; n = 2*n + 1 + int'(pl[n]); end end
  always_comb begin automatic int n = 0; pn = pl; if (lk & hit) for (int l = 0; l < 6; l++) begin pn[n] = ~hi[5-l]; n = 2*n + 1 + int'(hi[5-l]); end end
  always_ff @(posedge clk) if (rst) begin pl <= 0; for (int i = 0; i < E; i++) e[i] <= '0; end else begin pl <= pn; if (fl) begin for (int i = 0; i < E; i++) if (fa || e[i].as == as && !e[i].g) e[i].v <= 0; end else if (wr) e[vi] <= '{1'b1, wg, as, wv, wp}; end
endmodule
