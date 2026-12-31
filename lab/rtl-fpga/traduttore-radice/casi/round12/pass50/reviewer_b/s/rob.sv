module rob #(parameter N=SIZE, W=4, L=$clog2(N))(input logic clk, rst_n, input logic [W-1:0] av, input logic [W-1:0][31:0] apc, input logic [W-1:0][4:0] ard, input logic [W-1:0] wv, wx, input logic [W-1:0][L-1:0] wi, input logic [W-1:0][31:0] wd, output logic [W-1:0] cv, output logic [W-1:0][4:0] crd, output logic [W-1:0][31:0] cd, output logic full, flush, output logic [31:0] epc);
  typedef struct packed { logic v, dn, ex; logic [4:0] rd; logic [31:0] pc, d; } e_t; e_t rb [N]; logic [L-1:0] h, t; logic [L:0] n; logic [2:0] na, nc;
  always_comb begin automatic logic stop = 0; cv = '0; crd = '0; cd = '0; flush = 0; epc = '0; nc = 0; na = 0;
    for (int i = 0; i < W; i++) begin automatic e_t e = rb[L'(h + i)]; if (!stop && e.v && e.dn) begin if (e.ex) begin flush = 1; epc = e.pc; stop = 1; end else begin cv[i] = 1; crd[i] = e.rd; cd[i] = e.d; nc++; end end else stop = 1; end
    for (int i = 0; i < W; i++) na += av[i]; end
  assign full = n > N - W;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin h <= 0; t <= 0; n <= 0; foreach (rb[i]) rb[i].v <= 0; end
    else if (flush) begin h <= 0; t <= 0; n <= 0; foreach (rb[i]) rb[i].v <= 0; end
    else begin automatic logic [L-1:0] p = t; for (int i = 0; i < W; i++) if (av[i] && !full) begin rb[p] <= '{v: 1, dn: 0, ex: 0, rd: ard[i], pc: apc[i], d: '0}; p++; end t <= p;
      for (int i = 0; i < W; i++) if (wv[i]) begin rb[wi[i]].dn <= 1; rb[wi[i]].ex <= wx[i]; rb[wi[i]].d <= wd[i]; end
      for (int i = 0; i < W; i++) if (cv[i]) rb[L'(h + i)].v <= 0; h <= h + nc; n <= n + (full ? 0 : na) - nc; end
endmodule
