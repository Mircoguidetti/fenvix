//C a04 clk=2
module bank #(parameter D = 64, W = 128) (input clk, input ce, we, input [$clog2(D)-1:0] a, input [W/8-1:0] be, input [W-1:0] d, output logic [W-1:0] q, output logic qv);
  logic [W-1:0] m [D]; logic [W-1:0] r;
  always_ff @(posedge clk) begin
    qv <= ce & ~we;
    if (ce) if (we) begin for (int b = 0; b < W/8; b++) if (be[b]) m[a][8*b +: 8] <= d[8*b +: 8]; end else r <= m[a];
  end
  assign q = r;
endmodule
module a04 #(parameter B = 4, P = 4, W = 32, D = 16) (input clk, rst_n, input [P-1:0] req, we, input [P-1:0][$clog2(B*D)-1:0] addr, input [P-1:0][W/8-1:0] be, input [P-1:0][W-1:0] wd, output logic [P-1:0] gnt, output logic [P-1:0] rv, output logic [P-1:0][W-1:0] rd);
  localparam BW = $clog2(B), PW = $clog2(P);
  logic [B-1:0][P-1:0] rq, gr; logic [B-1:0][PW-1:0] ptr, sel, sel_q; logic [B-1:0][W-1:0] bq; logic [B-1:0] bqv, any;
  always_comb begin
    gnt = '0;
    for (int b = 0; b < B; b++) begin
      any[b] = 0; sel[b] = '0;
      for (int p = 0; p < P; p++) rq[b][p] = req[p] & (addr[p][BW-1:0] == BW'(b));
      for (int k = P-1; k >= 0; k--) begin automatic logic [PW-1:0] c = ptr[b] + PW'(k); if (rq[b][c]) begin any[b] = 1; sel[b] = c; end end
      gr[b] = any[b] ? P'(1) << sel[b] : '0; gnt |= gr[b];
    end
  end
  for (genvar b = 0; b < B; b++) begin : gb
    bank #(.D(D), .W(W)) u(.clk, .ce(any[b]), .we(we[sel[b]]), .a(addr[sel[b]][BW +: $clog2(D)]), .be(be[sel[b]]), .d(wd[sel[b]]), .q(bq[b]), .qv(bqv[b]));
    always_ff @(posedge clk or negedge rst_n) if (!rst_n) ptr[b] <= '0; else if (any[b]) ptr[b] <= sel[b] + 1'b1;
    always_ff @(posedge clk) if (any[b]) sel_q[b] <= sel[b];
  end
  always_comb begin rv = '0; rd = '0; for (int b = 0; b < B; b++) if (bqv[b]) begin rv[sel_q[b]] = 1; rd[sel_q[b]] = bq[b]; end end
endmodule
