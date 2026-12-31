package fp_pkg;
  typedef struct packed { logic s; logic [7:0] e; logic [6:0] m; } bf16_t;
  typedef struct packed { logic s; logic [7:0] e; logic [22:0] m; } fp32_t;
  typedef enum logic [2:0] {ZERO, SUB, NORM, INF, NAN} cls_e;
  function automatic cls_e cls(bf16_t x);
    unique case (1'b1)
      (x.e == '1 && x.m != 0): return NAN;
      (x.e == '1 && x.m == 0): return INF;
      (x.e == 0): return ZERO;
      default: return NORM;
    endcase
  endfunction
  function automatic logic [4:0] lzc(input logic [27:0] v);
    lzc = 5'd28; for (int i = 0; i < 28; i++) if (v[i]) lzc = 5'(27 - i);
  endfunction
endpackage
module bmul import fp_pkg::*; (input logic clk, en, input bf16_t a, b, output fp32_t z);
  logic [15:0] p; logic signed [9:0] e; cls_e ca, cb; fp32_t r;
  always_comb begin
    ca = cls(a); cb = cls(b); p = {1'b1, a.m} * {1'b1, b.m}; e = $signed({2'b0, a.e}) + $signed({2'b0, b.e}) - 10'sd127 + 10'(p[15]);
    r.s = a.s ^ b.s; r.e = e[7:0]; r.m = p[15] ? {p[14:0], 8'b0} : {p[13:0], 9'b0};
    if (ca == NAN || cb == NAN || (ca == INF && cb == ZERO) || (ca == ZERO && cb == INF)) r = '{s: 1'b0, e: '1, m: 23'h400000};
    else if (ca == INF || cb == INF || (e >= 255 && ca != ZERO && cb != ZERO)) begin r.e = '1; r.m = '0; end
    else if (ca == ZERO || cb == ZERO || e <= 0) begin r.e = '0; r.m = '0; end
  end
  always_ff @(posedge clk) if (en) z <= r;
endmodule
module fadd import fp_pkg::*; (input logic clk, rst_n, en, input fp32_t a, b, output fp32_t z);
  fp32_t l, s, r; logic [27:0] ml, ms, sh; logic [28:0] sum; logic [7:0] d; logic st; logic [4:0] n; logic signed [9:0] e; logic [23:0] rnd; logic up;
  always_comb begin
    {l, s} = {a.e, a.m} >= {b.e, b.m} ? {a, b} : {b, a};
    ml = {1'b0, l.e != 0, l.m, 3'b0}; ms = {1'b0, s.e != 0, s.m, 3'b0}; d = l.e - s.e;
    if (d > 27) begin sh = '0; st = |ms; end
    else begin sh = ms >> d; st = |(ms & ~(28'hFFFFFFF << d)); end
    sh[0] |= st;
    sum = (l.s == s.s) ? {1'b0, ml} + {1'b0, sh} : {1'b0, ml} - {1'b0, sh};
    n = lzc(sum[27:0]); e = $signed({2'b0, l.e}) + 10'sd1 - $signed({5'b0, n});
    sum = sum << n; up = sum[3] & (|sum[2:0] | sum[4]); rnd = {1'b0, sum[26:4]} + 24'(up);
    r.s = l.s; r.e = e[7:0] + 8'(rnd[23]); r.m = rnd[22:0];
    if (n == 28) r = '0; else if (e <= 0) begin r.e = 0; r.m = 0; end
    if (l.e == '1) r = (s.e == '1 && l.s != s.s || l.m != 0) ? 32'h7fc00000 : l;
  end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) z <= '0; else if (en) z <= r;
endmodule
module t import fp_pkg::*; #(parameter N = 64) (input logic clk, rst_n, en, clr, input bf16_t [N-1:0] a, b, output fp32_t acc);
  localparam L = $clog2(N);
  fp32_t nd [2*N-1]; fp32_t fb;
  for (genvar i = 0; i < N; i++) begin : m bmul u (.clk, .en, .a(a[i]), .b(b[i]), .z(nd[N-1+i])); end
  for (genvar i = 0; i < N-1; i++) begin : t fadd u (.clk, .rst_n, .en, .a(nd[2*i+1]), .b(nd[2*i+2]), .z(nd[i])); end
  assign fb = clr ? '0 : acc;
  fadd ac (.clk, .rst_n, .en, .a(nd[0]), .b(fb), .z(acc));
endmodule
