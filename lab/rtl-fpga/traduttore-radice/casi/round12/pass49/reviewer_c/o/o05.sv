//C o05 clk=2
// 4-lane FP32 adder tree with denormals flush, 2 path, written with structs and functions, plus int-to-float and compare
package f32; typedef struct packed { logic s; logic [7:0] e; logic [22:0] f; } f_t;
 function automatic f_t add(input f_t a, b); f_t x, y; logic [26:0] mx, my; logic [27:0] r; logic [7:0] d; logic [4:0] lz; logic signed [9:0] e; logic st; logic up;
  if ({a.e, a.f} >= {b.e, b.f}) begin x = a; y = b; end else begin x = b; y = a; end
  if (&x.e) return (|x.f || (&y.e && (|y.f || x.s != y.s))) ? 32'h7fc00000 : x; if (y.e == 0) return x.e == 0 ? f_t'({x.s & y.s, 31'b0}) : x;
  mx = {1'b1, x.f, 3'b0}; my = {1'b1, y.f, 3'b0}; d = x.e - y.e; st = 0; if (d > 26) begin my = 27'd1; end else begin for (int i = 0; i < 27; i++) if (i < d) st |= my[i]; my = my >> d; my[0] |= st; end
  r = x.s == y.s ? {1'b0, mx} + {1'b0, my} : {1'b0, mx} - {1'b0, my}; e = 10'(x.e); if (r == 0) return '0;
  if (r[27]) begin r = {1'b0, r[27:2], r[1] | r[0]}; e++; end else begin lz = 0; for (int i = 0; i < 27; i++) if (r[i]) lz = 5'(26 - i); r <<= lz; e -= 10'(lz); end
  up = r[2] & (r[1] | r[0] | r[3]); r = {1'b0, r[27:3]} + 28'(up); if (r[24]) begin r >>= 1; e++; end if (e <= 0) return f_t'({x.s, 31'b0}); if (e >= 255) return {x.s, 8'hff, 23'b0}; return {x.s, e[7:0], r[22:0]}; endfunction
 function automatic f_t i2f(input logic signed [31:0] x); logic [31:0] m; logic [4:0] p; logic [31:0] n; logic [24:0] q; if (x == 0) return '0; m = x[31] ? -x : x; p = '0; for (int i = 0; i < 32; i++) if (m[i]) p = 5'(i); n = m << (31 - p); q = {1'b0, n[31:8]} + 25'(n[7] & (|n[6:0] | n[8])); return {x[31], 8'(127 + p) + 8'(q[24]), q[24] ? 23'(q >> 1) : q[22:0]}; endfunction
 function automatic logic lt(input f_t a, b); if ((&a.e && |a.f) || (&b.e && |b.f)) return 0; if (a.s != b.s) return a.s & |{a.e, a.f, b.e, b.f}; return a.s ? {b.e, b.f} < {a.e, a.f} : {a.e, a.f} < {b.e, b.f}; endfunction endpackage
module o05 import f32::*; #(parameter N = 64, L = $clog2(N))(input clk, input f_t [N-1:0] a, output f_t s, output f_t mx, output f_t [N-1:0] ps, input signed [N-1:0][31:0] i, output f_t [N-1:0] fi);
  f_t [L:0][N-1:0] t; assign t[0] = a; assign s = t[L][0]; f_t m;
  for (genvar l = 0; l < L; l++) for (genvar k = 0; k < (N >> (l+1)); k++) begin : g always_ff @(posedge clk) t[l+1][k] <= add(t[l][2*k], t[l][2*k+1]); end
  always_comb begin m = a[0]; for (int k = 1; k < N; k++) if (lt(m, a[k])) m = a[k]; end always_ff @(posedge clk) begin mx <= m; for (int k = 0; k < N; k++) begin fi[k] <= i2f(i[k]); ps[k] <= add(a[k], a[(k+1)%N]); end end
endmodule
