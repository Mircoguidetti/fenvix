// bfloat16 multiply-accumulate with rounding to even, lane saturation
package fp; typedef struct packed {logic s; logic [7:0] e; logic [6:0] m;} bf_t;
 function automatic int unsigned lzc(input logic [23:0] x); for (int i = 23; i >= 0; i--) if (x[i]) return 23 - i; return 24; endfunction
 function automatic bf_t mul(input bf_t a, b);
  logic [15:0] p; logic signed [9:0] e; logic g, st; logic [7:0] m; bf_t r;
  p = {8'b0, 1'b1, a.m} * {1'b1, b.m}; e = $signed({2'b0, a.e}) + $signed({2'b0, b.e}) - 10'sd127;
  if (p[15]) begin e++; m = p[15:8]; g = p[7]; st = |p[6:0]; end else begin m = p[14:7]; g = p[6]; st = |p[5:0]; end
  if (g && (st || m[0])) {r.m, e} = m == 8'hff ? {7'b0, e + 10'sd1} : {m[6:0] + 7'd1, e}; else {r.m, e} = {m[6:0], e};
  r.s = a.s ^ b.s; r.e = e <= 0 || a.e == 0 || b.e == 0 ? '0 : e >= 255 ? '1 : e[7:0]; if (r.e inside {0, 255}) r.m = '0; return r;
 endfunction
 function automatic bf_t add(input bf_t a, b);
  bf_t x, y, r; logic [23:0] mx, my, s; logic signed [9:0] e; int unsigned n; logic [7:0] sh;
  {x, y} = a[14:0] >= b[14:0] ? {a, b} : {b, a}; sh = x.e - y.e;
  mx = {2'b0, |x.e, x.m, 14'b0}; my = {2'b0, |y.e, y.m, 14'b0} >> (sh > 24 ? 24 : sh); s = x.s == y.s ? mx + my : mx - my;
  n = lzc(s); e = $signed({2'b0, x.e}) + 2 - signed'(10'(n)); s <<= n; r = '{s: x.s, e: e[7:0], m: s[22-:7]};
  if (s == 0 || e <= 0) r = '0; else if (e > 254) r = '{x.s, '1, '0}; return r;
 endfunction
endpackage
module c1 import fp::*; #(parameter N = 2) (input clk, rst_n, input v, clr, input bf_t [N-1:0] a, b, output bf_t [N-1:0] q, output logic ov);
 bf_t [N-1:0] p; logic [1:0] vv;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin q <= '0; vv <= '0; end else begin vv <= {vv[0], v};
  foreach (p[i]) begin if (v) p[i] <= mul(a[i], b[i]); if (vv[0]) q[i] <= add(clr ? '0 : q[i], p[i]); end end
 assign ov = vv[1];
endmodule
