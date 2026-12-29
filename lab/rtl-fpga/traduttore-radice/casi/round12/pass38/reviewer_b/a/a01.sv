package a01p;
 typedef struct packed { logic sign; logic [4:0] e; logic [9:0] m; } fp16_t;
 typedef struct packed { logic v; logic last; fp16_t [3:0] d; } beat_t;
 function automatic logic [4:0] lz(input logic [23:0] x); lz = 24; for (int i = 0; i < 24; i++) if (x[i]) lz = 5'(23 - i); endfunction
 function automatic fp16_t fmul(fp16_t a, fp16_t b);
  logic [21:0] p; logic signed [7:0] e; fp16_t r; p = {1'b1,a.m} * {1'b1,b.m}; e = $signed({3'b0,a.e}) + $signed({3'b0,b.e}) - 8'sd15;
  if (p[21]) begin p = p >> 1; e++; end
  r.sign = a.sign ^ b.sign; r.m = p[19:10]; r.e = e[4:0];
  if (p[9] && (p[10] || |p[8:0])) {r.e, r.m} = {r.e, r.m} + 1'b1;
  if (e <= 0 || a.e == 0 || b.e == 0) begin r.e = '0; r.m = '0; end else if (e >= 31) begin r.e = '1; r.m = '0; end
  return r; endfunction
 function automatic fp16_t fadd(fp16_t a, fp16_t b);
  logic [23:0] ma, mb, s; logic [4:0] d, n; logic signed [6:0] e; fp16_t r;
  if ({a.e,a.m} < {b.e,b.m}) begin fp16_t t; t = a; a = b; b = t; end
  d = a.e - b.e; ma = {2'b01, a.m, 12'b0}; mb = b.e == 0 ? '0 : {2'b01, b.m, 12'b0} >> d;
  s = a.sign == b.sign ? ma + mb : ma - mb; n = lz(s); s = s << n; e = $signed({2'b0,a.e}) - $signed({2'b0,n}) + 7'sd1;
  r.sign = a.sign; r.m = s[22:13]; r.e = e[4:0]; if (s == 0 || e <= 0) r = '0; else if (e >= 31) begin r.e = 5'h1f; r.m = 0; end
  return r; endfunction
endpackage
module a01 import a01p::*; (input clk, input rst_n, input beat_t a, input beat_t b, output logic ov, output fp16_t o, output fp16_t acc);
 fp16_t [3:0] p; fp16_t [1:0] s; logic [2:0] v, l;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin v <= 0; l <= 0; p <= '0; s <= '0; acc <= '0; o <= '0; ov <= 0; end else begin
  v <= {v[1:0], a.v & b.v}; l <= {l[1:0], a.last};
  foreach (p[i]) p[i] <= fmul(a.d[i], b.d[i]);
  for (int i = 0; i < 2; i++) s[i] <= fadd(p[2*i], p[2*i+1]);
  ov <= 0;
  if (v[1]) begin automatic fp16_t t = fadd(acc, fadd(s[0], s[1])); acc <= l[1] ? '0 : t; if (l[1]) begin o <= t; ov <= 1; end end
 end
endmodule
