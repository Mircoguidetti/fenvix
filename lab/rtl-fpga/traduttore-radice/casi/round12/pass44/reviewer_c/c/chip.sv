// weight-stationary systolic array with double-buffered weights, skew registers, saturation
package tpu_pkg;
  parameter int DW = 8, AW = 24;
  typedef logic signed [DW-1:0] data_t;
  typedef logic signed [AW-1:0] acc_t;
  typedef struct packed { logic valid; logic last; data_t d; } act_t;
  typedef enum logic [2:0] {S_IDLE, S_LOADW, S_SWAP, S_FEED, S_DRAIN, S_DONE} st_e;
  typedef struct packed { logic [3:0] shift; logic round; data_t zp; } quant_t;
  function automatic data_t requant(acc_t a, quant_t q);
    logic signed [AW:0] t;
    t = a;
    if (q.round && q.shift != 0) t = t + (25'sd1 <<< (q.shift - 1));
    t = t >>> q.shift;
    t = t + q.zp;
    if (t > 127) return 8'sd127;
    else if (t < -128) return -8'sd128;
    return t[DW-1:0];
  endfunction
endpackage
module pe import tpu_pkg::*; (input logic clk, rst_n, en, input logic wload, wswap, input data_t w_in, output data_t w_out,
   input act_t a_in, output act_t a_out, input acc_t s_in, output acc_t s_out);
  data_t w_shadow, w_act;
  logic signed [2*DW-1:0] prod;
  assign prod = a_in.d * w_act;
  assign w_out = w_shadow;
  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) begin w_shadow <= '0; w_act <= '0; a_out <= '0; s_out <= '0; end
    else begin
      if (wload) w_shadow <= w_in;
      if (wswap) w_act <= w_shadow;
      if (en) begin a_out <= a_in; s_out <= s_in + (a_in.valid ? acc_t'(prod) : '0); end
    end
endmodule
module skew #(parameter int N = 3, parameter type T = logic [7:0]) (input logic clk, rst_n, en, input T d, output T q);
  generate if (N == 0) begin : g0 assign q = d; end
  else begin : gn
    T sr [N];
    always_ff @(posedge clk or negedge rst_n)
      if (!rst_n) for (int i = 0; i < N; i++) sr[i] <= '0;
      else if (en) begin sr[0] <= d; for (int i = 1; i < N; i++) sr[i] <= sr[i-1]; end
    assign q = sr[N-1];
  end endgenerate
endmodule
module a1 import tpu_pkg::*; #(parameter int R = 4, C = 4) (input logic clk, rst_n, start, stall,
   input logic [7:0] len, input logic [R*DW-1:0] a_bus, input logic [C*DW-1:0] w_bus, input quant_t q,
   output logic [C*DW-1:0] y_bus, output logic [C-1:0] y_vld, output logic busy, done, output logic [15:0] perf_stall);
  st_e st, nx; logic [7:0] cnt;
  logic en; assign en = !stall;
  act_t a_w [R][C+1]; acc_t s_w [R+1][C]; data_t w_w [R+1][C];
  always_comb begin nx = st;
    unique case (st)
      S_IDLE: if (start) nx = S_LOADW;
      S_LOADW: if (cnt == R-1) nx = S_SWAP;
      S_SWAP: nx = S_FEED;
      S_FEED: if (en && cnt == len) nx = S_DRAIN;
      S_DRAIN: if (en && cnt == R+C) nx = S_DONE;
      S_DONE: nx = S_IDLE;
      default: nx = S_IDLE;
    endcase end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin st <= S_IDLE; cnt <= 0; perf_stall <= 0; end
    else begin st <= nx; if (nx != st) cnt <= 0; else if (st inside {S_LOADW} || en) cnt <= cnt + 1'b1;
      if (stall && st != S_IDLE && perf_stall != '1) perf_stall <= perf_stall + 1; end
  assign busy = st != S_IDLE; assign done = st == S_DONE;
  for (genvar r = 0; r < R; r++) begin : row
    act_t in;
    assign in = '{valid: st == S_FEED, last: cnt == len, d: a_bus[r*DW +: DW]};
    skew #(.N(r), .T(act_t)) u_sk (.clk, .rst_n, .en, .d(in), .q(a_w[r][0]));
    for (genvar c = 0; c < C; c++) begin : col
      pe u_pe (.clk, .rst_n, .en, .wload(st == S_LOADW), .wswap(st == S_SWAP), .w_in(w_w[r][c]), .w_out(w_w[r+1][c]),
        .a_in(a_w[r][c]), .a_out(a_w[r][c+1]), .s_in(s_w[r][c]), .s_out(s_w[r+1][c]));
    end
  end
  for (genvar c = 0; c < C; c++) begin : bot
    assign w_w[0][c] = w_bus[c*DW +: DW]; assign s_w[0][c] = '0;
    logic [C-1-c:0] v;
    always_ff @(posedge clk or negedge rst_n) if (!rst_n) v <= '0; else if (en) v <= (C-c)'({v, a_w[R-1][c].valid});
    assign y_vld[c] = v[0];
    always_ff @(posedge clk) if (en) y_bus[c*DW +: DW] <= requant(s_w[R][c], q);
  end
endmodule
module a1_8 (input logic clk, rst_n, start, stall, input logic [7:0] len, input logic [63:0] a_bus, w_bus, input tpu_pkg::quant_t q, output logic [63:0] y_bus, output logic [7:0] y_vld, output logic busy, done, output logic [15:0] perf_stall);
 a1 #(8,8) u (.*); endmodule
// bf16 MAC lane: multiply, align, add, LZC normalise, RNE
package fp_pkg;
  typedef struct packed { logic s; logic [7:0] e; logic [6:0] m; } bf16_t;
  typedef struct packed { logic s; logic [7:0] e; logic [22:0] m; } fp32_t;
  localparam bf16_t QNAN = '{s:1'b0, e:8'hff, m:7'h40};
  localparam fp32_t QNAN32 = '{s:1'b0, e:8'hff, m:23'h400000};
  function automatic logic is_nan(bf16_t x); return (&x.e) & (|x.m); endfunction
  function automatic logic is_inf(bf16_t x); return (&x.e) & ~(|x.m); endfunction
  function automatic logic is_zero(bf16_t x); return ~|x.e; endfunction  // FTZ
endpackage
module lzc #(parameter int W = 28, localparam int LW = $clog2(W+1)) (input logic [W-1:0] x, output logic [LW-1:0] n);
  always_comb begin n = LW'(W); for (int i = 0; i < W; i++) if (x[i]) n = LW'(W-1-i); end
endmodule
module fmul import fp_pkg::*; (input bf16_t a, b, output fp32_t y);
  logic [15:0] p; logic signed [9:0] e;
  always_comb begin
    p = {1'b1, a.m} * {1'b1, b.m};
    e = $signed({2'b0, a.e}) + $signed({2'b0, b.e}) - 10'sd127 + $signed({9'b0, p[15]});
    y.s = a.s ^ b.s;
    priority if (is_nan(a) || is_nan(b) || (is_inf(a) && is_zero(b)) || (is_zero(a) && is_inf(b))) y = QNAN32;
    else if (is_inf(a) || is_inf(b) || e >= 255) begin y.e = 8'hff; y.m = '0; end
    else if (is_zero(a) || is_zero(b) || e <= 0) begin y.e = '0; y.m = '0; end
    else begin y.e = e[7:0]; y.m = p[15] ? {p[14:0], 8'b0} : {p[13:0], 9'b0}; end
  end
endmodule
module fadd import fp_pkg::*; (input fp32_t a, b, output fp32_t y);
  fp32_t l, s; logic [7:0] d; logic [26:0] ml, ms; logic sticky, eff; logic [27:0] sum; logic [4:0] lz; logic [27:0] nrm; logic signed [9:0] e; logic up; logic [24:0] rd;
  always_comb begin
    {l, s} = ({a.e, a.m} >= {b.e, b.m}) ? {a, b} : {b, a};
    d = l.e - s.e; eff = l.s ^ s.s;
    ml = {|l.e, l.m, 3'b0}; ms = {|s.e, s.m, 3'b0};
    sticky = 1'b0;
    for (int i = 0; i < 27; i++) if (i < d) sticky |= ms[i];
    ms = (d > 26) ? 27'b0 : ms >> d; ms[0] = ms[0] | sticky;
    sum = eff ? {1'b0, ml} - {1'b0, ms} : {1'b0, ml} + {1'b0, ms};
  end
  lzc #(28) u_lzc (.x(sum), .n(lz));
  always_comb begin
    nrm = sum << lz; e = $signed({2'b0, l.e}) + 10'sd1 - $signed({5'b0, lz});
    up = nrm[3] & (nrm[2] | nrm[1] | nrm[0] | nrm[4]);
    rd = {1'b0, nrm[27:4]} + 25'(up);
    if (rd[24]) e++;
    y = '{s: l.s, e: e[7:0], m: rd[24] ? rd[23:1] : rd[22:0]};
    if (&l.e) y = ((|l.m) || ((&s.e) && ((|s.m) || eff))) ? QNAN32 : l;
    else if (sum == '0) y = '0;
    else if (e <= 0) y = '{s: l.s, default: '0};
    else if (e >= 255) y = '{l.s, 8'hff, 23'd0};
  end
endmodule
module a2 import fp_pkg::*; #(parameter int L = 2) (input logic clk, arst_n, vld, clr, input bf16_t [L-1:0] a, b, output fp32_t [L-1:0] acc, output bf16_t out_bf, output logic [L-1:0] ov);
  fp32_t [L-1:0] m, mq, s; logic vq, cq;
  for (genvar i = 0; i < L; i++) begin : ln
    fmul u_m (.a(a[i]), .b(b[i]), .y(m[i]));
    fadd u_a (.a(cq ? '0 : acc[i]), .b(mq[i]), .y(s[i]));
    always_ff @(posedge clk, negedge arst_n) if (~arst_n) begin mq[i] <= '0; acc[i] <= '0; end
      else begin if (vld) mq[i] <= m[i]; if (vq) acc[i] <= s[i]; end
    assign ov[i] = &acc[i].e;
  end
  always_ff @(posedge clk, negedge arst_n) if (~arst_n) {vq, cq} <= '0; else {vq, cq} <= {vld, clr & vld};
  always_comb begin fp32_t x; logic [15:0] t; x = acc[0];
    t = {x.s, x.e, x.m[22:16]} + 16'(x.m[15] & (|x.m[14:0] | x.m[16]));
    out_bf = (&x.e && |x.m) ? QNAN : bf16_t'(t); end
endmodule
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
// fp8 (E4M3/E5M2) decode/encode, fp16 dot product with aligned accumulation in fixed point
package f8;
 typedef enum logic {E4M3, E5M2} fmt_e; typedef struct packed {logic sgn; logic signed [5:0] ex; logic [3:0] man; logic nan; logic inf; logic zero;} unp_t;
 function automatic unp_t unpack8(logic [7:0] x, fmt_e f); unp_t u; logic [2:0] m; int unsigned lz; u = '0; u.sgn = x[7];
   if (f == E4M3) begin u.nan = &x[6:0]; u.zero = x[6:0] == 0; if (x[6:3] == 0) begin m = x[2:0]; lz = 0; for (int i = 2; i >= 0; i--) begin if (m[i]) break; lz++; end u.man = {1'b0, m} << (lz + 1); u.ex = 6'(-6 - int'(lz) - 1); end else begin u.man = {1'b1, x[2:0]}; u.ex = 6'(int'(x[6:3]) - 7); end end
   else begin u.nan = &x[6:2] && x[1:0] != 0; u.inf = &x[6:2] && x[1:0] == 0; u.zero = ~|x[6:0]; if (x[6:2] == 0) begin u.man = x[1] ? {1'b1, x[0], 2'b0} : 4'b1000; u.ex = x[1] ? -6'sd15 : -6'sd16; end else begin u.man = {1'b1, x[1:0], 1'b0}; u.ex = 6'($signed({1'b0, x[6:2]}) - 6'sd15); end end
   return u; endfunction
endpackage
module c2 import f8::*; #(parameter int N = 4) (input logic clk, input logic rst, input fmt_e fmt, input logic en, clr, input logic [N-1:0][7:0] a, b, output logic signed [47:0] acc, output logic nan, output logic [15:0] h, output logic [7:0] f43);
  unp_t ua [N], ub [N]; logic signed [47:0] t [N]; logic signed [47:0] s; logic anynan, clrq, enq;
  for (genvar i = 0; i < N; i++) begin : d assign ua[i] = unpack8(a[i], fmt); assign ub[i] = unpack8(b[i], fmt);
    always_ff @(posedge clk) begin automatic logic [7:0] p = ua[i].man * ub[i].man; automatic logic signed [6:0] e = 7'(ua[i].ex) + 7'(ub[i].ex); automatic logic [47:0] mg;
      if (ua[i].zero | ub[i].zero) mg = 0; else if (e >= -18) mg = 48'(p) << (e + 18 > 39 ? 39 : e + 18); else mg = 48'(p) >> -(e + 18);
      t[i] <= ua[i].sgn ^ ub[i].sgn ? -$signed(mg) : $signed(mg); end end
  always_ff @(posedge clk) begin anynan <= 0; for (int i = 0; i < N; i++) if (ua[i].nan || ub[i].nan || ua[i].inf || ub[i].inf) anynan <= 1; enq <= en & ~rst; clrq <= clr; end
  always_comb begin s = '0; for (int i = 0; i < N; i++) s += t[i]; end
  always_ff @(posedge clk) if (rst) begin acc <= '0; nan <= 0; end else if (enq) begin acc <= (clrq ? 48'sd0 : acc) + s; nan <= anynan | (nan & ~clrq); end
  // to fp16, RNE, lsb weight 2^-24
  always_comb begin : tofp16 logic [47:0] m; logic [5:0] lz; logic [47:0] n; logic signed [7:0] e; logic g, st; logic [15:0] r;
    m = acc[47] ? -acc : acc; lz = 6'd48; for (int i = 47; i >= 0; i--) if (m[i]) begin lz = 6'(47 - i); break; end
    n = m << lz; e = 8'sd23 - 8'(lz) + 8'sd15; h = '0; r = '0; g = 0; st = 0;
    if (nan) h = 16'h7e00; else if (m == 0) h = {acc[47], 15'h0};
    else if (e <= 0) begin n = n >> (1 - e); g = n[36]; st = |n[35:0]; r = {6'b0, n[46:37]}; h = r + 16'(g & (st | n[37])); h[15] = acc[47]; end
    else begin g = n[36]; st = |n[35:0]; r = {1'b0, e[4:0], n[46:37]} + 16'(g & (st | n[37])); h = (e >= 31 || r[14:10] == 31) ? 16'h7c00 : r; h[15] = acc[47]; end end
  function automatic logic [7:0] enc43(logic [15:0] x); logic signed [6:0] e; logic [3:0] m; logic [10:0] f; 
    e = $signed({2'b0, x[14:10]}) - 7'sd8; f = {1'b1, x[9:0]};
    if (&x[14:10]) return {x[15], 7'h7f};
    if (e >= 16) return {x[15], 7'h7e};
    if (e <= 0) begin if (e < -3) return {x[15], 7'h0}; f = f >> (1 - e); m = {1'b0, f[9:7]} + 4'(f[6] & (|f[5:0] | f[7])); return {x[15], 3'b0, m}; end
    m = {1'b0, f[9:7]} + 4'(f[6] & (|f[5:0] | f[7])); 
    if (m[3]) e = e + 1; if (e >= 16 || e == 15 && m[2:0] == 7) return {x[15], 7'h7e}; return {x[15], e[3:0], m[2:0]}; endfunction
  assign f43 = enc43(h);
endmodule
// tile glue: package types through 3 levels, parameter arrays, unpacked array ports with slices, wires with inits, functions with ref-free outputs, casez priority, z-free muxes
package tp; parameter int BANKS = 4; typedef logic [31:0] word_t; typedef word_t line_t [BANKS]; typedef struct packed {logic w; logic [5:0] row; logic [1:0] bank; logic [3:0] be; word_t d;} breq_t;
  typedef enum logic [1:0] {RR, PRIO, AGE} arb_e; parameter arb_e ARB [3] = '{RR, PRIO, AGE}; endpackage
module arb import tp::*; #(parameter arb_e K = RR, parameter int N = 3) (input logic clk, rst_n, input logic [N-1:0] rq, input logic [N-1:0][3:0] pri, output logic [N-1:0] gn);
  if (K == RR) begin : a logic [2*N-1:0] dbl, g2; logic [N-1:0] base; assign dbl = {rq, rq}; assign g2 = dbl & ~(dbl - (2*N)'(base)); assign gn = g2[N-1:0] | g2[2*N-1:N]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) base <= N'(1); else if (|gn) base <= {gn[N-2:0], gn[N-1]}; end
  else if (K == PRIO) begin : b always_comb begin gn = '0; for (int i = 0; i < N; i++) if (rq[i]) begin gn = '0; gn[i] = 1; end end end
  else begin : c always_comb begin logic [3:0] best; int w; best = '0; w = -1; gn = '0; for (int i = 0; i < N; i++) if (rq[i] && (w < 0 || pri[i] > best)) begin best = pri[i]; w = i; end if (w >= 0) gn[w] = 1'b1; end end
endmodule
module mbank import tp::*; #(parameter int ID = 0) (input logic clk, rst_n, input logic [2:0] rq, input breq_t r [3], input logic [2:0][3:0] pri, output logic [2:0] gn, output word_t q, output logic qv, output logic [1:0] qs);
  arb #(.K(ARB[ID % 3])) u_a (.clk, .rst_n, .rq, .pri, .gn); breq_t s; always_comb begin s = 'x; unique case (1'b1) gn[0]: s = r[0]; gn[1]: s = r[1]; gn[2]: s = r[2]; default: s = '0; endcase end
  word_t mem [64]; always_ff @(posedge clk) if (|gn) begin if (s.w) begin for (int b = 0; b < 4; b++) if (s.be[b]) mem[s.row][b*8+:8] <= s.d[b*8+:8]; end else q <= mem[s.row]; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin qv <= 0; qs <= 0; end else begin qv <= |gn & ~s.w; qs <= gn[2] ? 2 : gn[1] ? 1 : 0; end
endmodule
module i1 import tp::*; (input logic clk, rst_n, input logic [2:0] v, input breq_t r [3], input logic [2:0][3:0] pri, output logic [2:0] rdy, output line_t q, output logic [BANKS-1:0] qv, output word_t rs [3], output logic [2:0] rv, output logic [7:0] hist [3]);
  logic [2:0] g [BANKS]; logic [1:0] qs [BANKS];
  for (genvar b = 0; b < BANKS; b++) begin : bk wire [2:0] rq; for (genvar i = 0; i < 3; i++) assign rq[i] = v[i] && r[i].bank == b; mbank #(b) u (.clk, .rst_n, .rq(rq), .r(r), .pri, .gn(g[b]), .q(q[b]), .qv(qv[b]), .qs(qs[b])); end
  always_comb begin rdy = '0; foreach (g[b]) rdy |= g[b]; end
  always_comb begin rv = '0; for (int i = 0; i < 3; i++) begin rs[i] = '0; for (int b = 0; b < BANKS; b++) if (qv[b] && qs[b] == i) begin rs[i] = rs[i] | q[b]; rv[i] = 1'b1; end end end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) hist <= '{default: '0}; else foreach (hist[i]) if (v[i] & ~rdy[i] && hist[i] != 8'hff) hist[i] <= hist[i] + 8'd1;
endmodule
// memory-mapped DMA channel array w/ struct-of-registers, 2D transfer, channel generate, weighted round robin, CRC32 wide, timeouts, sticky errors, func with struct return & nested calls
package dp; typedef struct packed {logic [23:0] src, dst; logic [9:0] xl, yl; logic signed [11:0] ss, ds; logic [1:0] w; logic en;} dsc_t; typedef struct packed {logic [23:0] s, d; logic [9:0] x, y; logic busy, done, err;} chs_t;
 function automatic logic [2:0] sz(logic [1:0] w); return 3'b001 << w; endfunction
 function automatic chs_t step(chs_t c, dsc_t d); chs_t n; n = c; if (c.x + 10'(sz(d.w)) >= d.xl) begin n.x = '0; n.y = c.y + 1; n.s = c.s + 24'(signed'(d.ss)); n.d = c.d + 24'(signed'(d.ds)); if (n.y == d.yl) begin n.busy = 0; n.done = 1; end end else begin n.x = c.x + 10'(sz(d.w)); end n.err = c.err | (d.w == 2'd3) | misal(c, d); return n; endfunction
 function automatic logic misal(chs_t c, dsc_t d); case (d.w) 0: return 0; 1: return c.s[0] | c.d[0]; default: return |c.s[1:0] || |c.d[1:0]; endcase endfunction
 function automatic logic [31:0] crc32(logic [31:0] c, logic [31:0] d); for (int i = 0; i < 32; i++) c = (c >> 1) ^ ((c[0] ^ d[i]) ? 32'hEDB88320 : 32'h0); return c; endfunction endpackage
module j2 import dp::*; #(parameter int NC = 3) (input logic clk, rst_n, input logic [NC-1:0] go, input dsc_t [NC-1:0] d, input logic [NC-1:0][1:0] wt, output logic mv, output logic [$clog2(NC)-1:0] mc, output logic [23:0] ms, md, input logic mr, input logic [31:0] rdat, output chs_t [NC-1:0] st, output logic [31:0] crc, output logic to);
  logic [NC-1:0] rq; logic [1:0] cr; logic [$clog2(NC)-1:0] cur; logic [6:0] tcnt; for (genvar i = 0; i < NC; i++) assign rq[i] = st[i].busy;
  function automatic logic [$clog2(NC)-1:0] nxt(logic [NC-1:0] r, logic [$clog2(NC)-1:0] c); nxt = c; for (int i = NC; i >= 1; i--) begin int k; k = int'(c) + i; if (k >= NC) k -= NC; if (r[k]) nxt = $clog2(NC)'(k); end endfunction
  assign mv = cur < NC && rq[cur]; assign mc = cur; assign ms = st[cur].s + 24'(st[cur].x); assign md = st[cur].d + 24'(st[cur].x); assign to = &tcnt;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin st <= '0; cur <= '0; cr <= '0; crc <= '1; tcnt <= '0; end else begin
    for (int i = 0; i < NC; i++) if (go[i] && !st[i].busy && d[i].en) begin st[i] <= '{s: d[i].src, d: d[i].dst, busy: d[i].xl != 0 && d[i].yl != 0, done: d[i].xl == 0 || d[i].yl == 0, default: '0}; end
    if (mv && mr) begin st[cur] <= step(st[cur], d[cur]); crc <= crc32(crc, rdat); tcnt <= '0; if (cr >= wt[cur]) begin cr <= '0; cur <= nxt(rq, cur); end else cr <= cr + 1; end else begin if (!mv) begin cur <= nxt(rq, cur); cr <= '0; end else if (!to) tcnt <= tcnt + 1; end end
endmodule
// load/store unit: AXI-like burst splitter, strided/indexed addresses, outstanding table, realign, store buffer with forwarding
interface axi_if #(parameter int AW = 20, DW = 64, IW = 2) (input logic clk); logic arv, arr, rv, rr, rl; logic [AW-1:0] ara; logic [3:0] arl; logic [IW-1:0] ari, ri; logic [DW-1:0] rd;
  modport m(output arv, ara, arl, ari, rr, input arr, rv, rd, ri, rl); modport s(input arv, ara, arl, ari, rr, output arr, rv, rd, ri, rl); endinterface
module split #(parameter int AW = 20) (input logic clk, rst_n, input logic v, output logic r, input logic [AW-1:0] a, input logic [9:0] bytes, axi_if.m m, output logic [2:0] infl);
  logic [AW-1:0] ca; logic [9:0] left; logic act; logic [1:0] id; logic [10:0] to4k; logic [9:0] chunk; logic [6:0] mxb; logic [12:0] d4;
  assign d4 = 13'd4096 - 13'(ca[11:0]); assign mxb = 7'd64 - 7'(ca[2:0]);
  always_comb begin chunk = left; if (chunk > 10'(mxb)) chunk = 10'(mxb); if (13'(chunk) > d4) chunk = d4[9:0]; end
  assign m.arv = act && infl != 4; assign m.ara = {ca[AW-1:3], 3'b0}; assign m.arl = 4'((10'(ca[2:0]) + chunk + 10'd7) >> 3) - 4'd1; assign m.ari = id; assign r = ~act;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin act <= 0; id <= 0; ca <= 0; left <= 0; infl <= 0; end else begin
    if (r && v) begin act <= bytes != 0; ca <= a; left <= bytes; end else if (m.arv && m.arr) begin ca <= ca + AW'(chunk); left <= left - chunk; id <= id + 1; if (left == chunk) act <= 0; end
    unique case ({m.arv && m.arr, m.rv && m.rr && m.rl}) 2'b10: infl <= infl + 1; 2'b01: infl <= infl - 1; default: ; endcase end
endmodule
module f2 (input logic clk, rst_n, v, input logic [19:0] a, input logic [9:0] bytes, output logic r, output logic arv, input logic arr, output logic [19:0] ara, output logic [3:0] arl, output logic [1:0] ari, input logic rv, rl, input logic [1:0] ri, input logic [63:0] rd, output logic [2:0] infl, input logic [2:0] sh, output logic [63:0] al, output logic alv,
   input logic sv, input logic [7:0] sa, input logic [31:0] sd, input logic [3:0] sb, input logic lv, input logic [7:0] la, output logic [31:0] lq, output logic [3:0] lhit, input logic drain, output logic sfull);
  axi_if m (.clk); split u (.clk, .rst_n, .v, .r, .a, .bytes, .m(m.m), .infl); assign {arv, ara, arl, ari} = {m.arv, m.ara, m.arl, m.ari}; assign m.arr = arr; assign {m.rv, m.rl, m.ri, m.rd} = {rv, rl, ri, rd}; assign m.rr = infl != 0;
  logic [63:0] hold; always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin hold <= '0; al <= '0; alv <= 0; end else begin alv <= m.rv & m.rr; if (m.rv & m.rr) begin hold <= m.rd; al <= 64'({m.rd, hold} >> {sh, 3'b000}); end end
  typedef struct packed {logic v; logic [5:0] a; logic [31:0] d; logic [3:0] b;} sb_t; sb_t [3:0] q; logic [1:0] h, t; logic [2:0] n; assign sfull = n == 4;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin q <= '0; h <= 0; t <= 0; n <= 0; end else begin
     if (sv && !sfull) begin q[t] <= '{v: 1'b1, a: sa[7:2], d: sd, b: sb}; t <= t + 2'd1; end if (drain && n != 0) begin q[h].v <= 1'b0; h <= h + 2'd1; end n <= n + 3'(sv && !sfull) - 3'(drain && n != 0); end
  always_comb begin lq = '0; lhit = '0; for (int k = 0; k < 4; k++) begin automatic logic [1:0] i = h + 2'(k); if (lv && q[i].v && q[i].a == la[7:2]) for (int b = 0; b < 4; b++) if (q[i].b[b]) begin lq[8*b +: 8] = q[i].d[8*b +: 8]; lhit[b] = 1'b1; end end end
endmodule
module chip (input logic clk, clk2, arst_n, input logic [9:0] a, input logic [31:0] wd, input logic we, scan, output logic [31:0] rdata, output logic irq);
  logic [1:0] rs; logic rn; always_ff @(posedge clk or negedge arst_n) if (!arst_n) rs <= '0; else rs <= {rs[0], 1'b1}; assign rn = rs[1];
  logic [31:0] cfg [0:31]; for (genvar i = 0; i < 32; i++) begin : c always_ff @(posedge clk or negedge rn) if (!rn) cfg[i] <= 32'(i * 32'h01010101); else if (we && a[4:0] == i && a[9:5] == 0) cfg[i] <= wd; end
  logic lat, gclk; always_latch if (!clk) lat = cfg[0][0] | scan; assign gclk = clk & lat; logic pulse; assign pulse = we && a[9:5] == 1;
  logic [31:0] yb, yv; logic busy, done; logic [15:0] ps; logic [3:0] yvv;
  a1 #(4, 4) u_sa (.clk(gclk), .rst_n(rn), .start(pulse & a[0]), .stall(cfg[0][1]), .len(cfg[1][7:0]), .a_bus(cfg[2]), .w_bus(cfg[3]), .q(cfg[4][$bits(tpu_pkg::quant_t)-1:0]), .y_bus(yb), .y_vld(yvv), .busy, .done, .perf_stall(ps));
  fp_pkg::fp32_t [1:0] acc; fp_pkg::bf16_t ob; logic [1:0] ov; a2 #(2) u_fp (.clk(gclk), .arst_n(rn), .vld(yvv[0]), .clr(cfg[0][2]), .a({cfg[5][15:0], yb[15:0]}), .b(cfg[6]), .acc, .out_bf(ob), .ov);
  logic [2:0] gn, rv, er; logic [2:0][31:0] rq; logic act, lq; logic [31:0] cf; a4 u_sp (.clk, .rst_n(rn), .go(pulse & a[1]), .lim(cfg[7][23:0]), .stride({cfg[8], cfg[9]}), .base(cfg[10][15:0]), .rq({yvv[1], cfg[0][4:3]}), .rw(cfg[0][7:5]), .ra(cfg[11][20:0]), .rd({yb, cfg[12], cfg[13]}), .inj(cfg[0][9:8]), .gnt(gn), .rv, .rq_d(rq), .err(er), .act, .lastq(lq), .conflicts(cf));
  logic signed [47:0] ac8; logic nan; logic [15:0] h; logic [7:0] f43; c2 #(4) u_f8 (.clk(clk2), .rst(~rn), .fmt(f8::fmt_e'(cfg[0][10])), .en(rv[0]), .clr(cfg[0][11]), .a(rq[0]), .b(cfg[14]), .acc(ac8), .nan, .h, .f43);
  dp::dsc_t [2:0] dd; assign dd = (3*$bits(dp::dsc_t))'({cfg[15], cfg[16], cfg[17], cfg[18], cfg[19], cfg[20], cfg[21], cfg[22], cfg[23]}); logic mv; logic [1:0] mc; logic [23:0] ms, md; dp::chs_t [2:0] st; logic [31:0] crc; logic to; j2 #(3) u_dma (.clk, .rst_n(rn), .go({3{pulse}} & a[4:2]), .d(dd), .wt(cfg[24][5:0]), .mv, .mc, .ms, .md, .mr(~act), .rdat(rq[1]), .st, .crc, .to);
  always_ff @(posedge clk or negedge rn) if (!rn) begin rdata <= '0; irq <= 0; end else begin irq <= done | to | (|er) | nan | st[0].done; case (a[8:5]) 0: rdata <= cfg[a[4:0]]; 1: rdata <= yb; 2: rdata <= {ps, h}; 3: rdata <= {ob, f43, ov, 6'b0}; 4: rdata <= acc[a[0]]; 5: rdata <= cf; 6: rdata <= crc; 7: rdata <= {8'(mc), ms ^ md}; 8: rdata <= ac8[47:16]; 9: rdata <= rq[a[1:0] % 3]; default: rdata <= {lq, act, busy, gn, rv, 23'(st[a[1:0] % 3])}; endcase end
endmodule
