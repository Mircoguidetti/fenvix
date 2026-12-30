// DMA address generator 4-dim strides, banked scratchpad, arbitration, byte enable, ECC
module agu #(parameter int D = 4, AW = 16, CW = 6) (input logic clk, rst_n, go, step, input logic [D-1:0][CW-1:0] lim, input logic signed [D-1:0][AW-1:0] stride, input logic [AW-1:0] base, output logic [AW-1:0] addr, output logic last, active);
  logic [D-1:0][CW-1:0] c; logic [D-1:0] wrap; logic [D-1:0][AW-1:0] off;
  always_comb begin logic carry; carry = step & active; 
    for (int i = 0; i < D; i++) begin wrap[i] = carry & (c[i] == lim[i]); carry = wrap[i]; end end
  assign last = active && (c == lim);
  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) begin c <= '0; off <= '0; active <= 0; end
    else if (go) begin c <= '0; off <= '0; active <= 1; end
    else if (active && step) begin
      for (int i = 0; i < D; i++) begin
        if (wrap[i]) begin c[i] <= '0; off[i] <= '0; end
        else begin c[i] <= c[i] + 1'b1; off[i] <= off[i] + stride[i]; break; end end
      if (last) active <= 0; end
  always_comb begin addr = base; foreach (off[i]) addr += off[i]; end
endmodule
module ecc_enc (input logic [31:0] d, output logic [6:0] p);
  localparam logic [31:0] M [6] = '{32'h56AAAD5B, 32'h9B33366D, 32'hE3C3C78E, 32'h03FC07F0, 32'h03FFF800, 32'hFC000000};
  always_comb begin for (int i = 0; i < 6; i++) p[i] = ^(d & M[i]); p[6] = ^d ^ (^p[5:0]); end
endmodule
module ecc_dec (input logic [31:0] d, input logic [6:0] p, output logic [31:0] q, output logic sbe, dbe);
  logic [6:0] c, s; logic par; ecc_enc u (.d, .p(c));
  assign s[5:0] = c[5:0] ^ p[5:0]; assign par = ^{d, p}; assign s[6] = par; assign sbe = par; assign dbe = !par && |s[5:0];
  function automatic logic [5:0] pos(int k); int n; pos = '0; n = 0;
    for (int i = 1; i < 64; i++) if ((i & (i-1)) != 0) begin if (n == k) begin pos = 6'(i); break; end n++; end endfunction
  always_comb for (int k = 0; k < 32; k++) q[k] = d[k] ^ (par && s[5:0] == pos(k));
endmodule
module bank #(parameter int DEP = 32, W = 39) (input logic clk, ce, we, input logic [$clog2(DEP)-1:0] a, input logic [W-1:0] d, output logic [W-1:0] q);
  (* ram_style = "block" *) logic [W-1:0] mem [DEP];
  always_ff @(posedge clk) if (ce) if (we) mem[a] <= d; else q <= mem[a];
endmodule
module a4 #(parameter int NB = 4, NR = 3, DEP = 32) (input logic clk, rst_n, go, input logic [3:0][5:0] lim, input logic [3:0][15:0] stride, input logic [15:0] base,
   input logic [NR-1:0] rq, rw, input logic [NR-1:0][$clog2(NB*DEP)-1:0] ra, input logic [NR-1:0][31:0] rd, input logic [1:0] inj, output logic [NR-1:0] gnt, output logic [NR-1:0] rv, output logic [NR-1:0][31:0] rq_d, output logic [NR-1:0] err, output logic act, lastq, output logic [31:0] conflicts);
  localparam int BW = $clog2(NB), AW = $clog2(NB*DEP);
  logic [15:0] ga; logic last, stepg; logic [NR:0] vr, vw; logic [NR:0][AW-1:0] va; logic [NR:0][31:0] vd; logic [NR:0] g;
  agu u_agu (.clk, .rst_n, .go, .step(stepg), .lim, .stride, .base, .addr(ga), .last, .active(act));
  assign vr = {act, rq}; assign vw = {1'b1, rw}; assign va = {ga[AW-1:0], ra}; assign vd = {{ga, ~ga}, rd}; assign stepg = g[NR]; assign gnt = g[NR-1:0];
  logic [NB-1:0][NR:0] bg; logic [NB-1:0][38:0] bq; logic [NB-1:0][$clog2(NR+1)-1:0] ptr;
  always_comb begin bg = '0; g = '0;
    for (int b = 0; b < NB; b++) begin : arb
      for (int k = 0; k <= NR; k++) begin automatic int r = (int'(ptr[b]) + k) % (NR+1);
        if (vr[r] && va[r][BW-1:0] == b) begin bg[b][r] = 1'b1; g[r] = 1'b1; break; end end end end
  for (genvar b = 0; b < NB; b++) begin : bk
    logic [31:0] wd; logic [6:0] wp; logic [AW-BW-1:0] a; logic we;
    always_comb begin wd = 'x; a = 'x; we = 0; for (int r = 0; r <= NR; r++) if (bg[b][r]) begin wd = vd[r]; a = va[r][AW-1:BW]; we = vw[r]; end end
    ecc_enc u_e (.d(wd), .p(wp));
    bank #(DEP) u_b (.clk, .ce(|bg[b]), .we, .a, .d({wp, wd} ^ 39'(inj)), .q(bq[b]));
    always_ff @(posedge clk or negedge rst_n) if (!rst_n) ptr[b] <= '0; else for (int r = 0; r <= NR; r++) if (bg[b][r]) ptr[b] <= (r == NR) ? '0 : ($bits(ptr[b]))'(r + 1);
  end
  logic [NR-1:0][BW-1:0] sel;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin rv <= '0; sel <= '0; lastq <= 0; conflicts <= '0; end
    else begin rv <= g[NR-1:0] & ~rw; lastq <= last & stepg; for (int r = 0; r < NR; r++) sel[r] <= ra[r][BW-1:0]; conflicts <= conflicts + 32'($countones(vr & ~g)); end
  for (genvar r = 0; r < NR; r++) begin : rsp logic s, d2; ecc_dec u_d (.d(bq[sel[r]][31:0]), .p(bq[sel[r]][38:32]), .q(rq_d[r]), .sbe(s), .dbe(d2)); assign err[r] = rv[r] & d2; end
endmodule
