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
