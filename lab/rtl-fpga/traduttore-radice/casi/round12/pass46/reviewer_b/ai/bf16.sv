package bf; typedef struct packed {logic s; logic [7:0] e; logic [6:0] m;} bf16; typedef struct packed {logic s; logic [9:0] e; logic [23:0] m;} wide_t;
 function automatic wide_t mul(bf16 a, b); mul.s = a.s ^ b.s; mul.e = a.e == 0 || b.e == 0 ? 0 : 10'(a.e) + 10'(b.e) - 10'd127; mul.m = a.e == 0 || b.e == 0 ? 0 : 24'({1'b1, a.m} * {1'b1, b.m}) << 7; endfunction
 function automatic wide_t add(wide_t a, b); wide_t x, y; logic [24:0] s; logic [9:0] sh; int n; if ($signed(a.e) < $signed(b.e)) begin x = b; y = a; end else begin x = a; y = b; end sh = x.e - y.e; y.m = sh > 23 ? 0 : y.m >> sh[4:0];
  if (x.s == y.s) begin s = x.m + y.m; add.s = x.s; end else if (x.m >= y.m) begin s = x.m - y.m; add.s = x.s; end else begin s = y.m - x.m; add.s = y.s; end
  add.e = x.e; if (s[24]) begin add.m = s[24:1]; add.e++; end else begin n = 0; for (int i = 23; i >= 0; i--) if (s[i]) begin n = 23 - i; break; end add.m = s[23:0] << n; add.e -= 10'(n); if (s == 0) add = '0; end endfunction
 function automatic bf16 rnd(wide_t a); if (a.m == 0 || $signed(a.e) <= 0) return '{s: a.s, default: 0}; if ($signed(a.e) > 254) return {a.s, 8'hff, 7'd0}; return {a.s, {a.e[7:0], a.m[22:16]} + 15'(a.m[15] & (|a.m[14:0] | a.m[16]))}; endfunction endpackage
module bf16dot import bf::*; #(N=16) (input clk, en, input bf16 [N-1:0] a, b, input bf16 acc, output bf16 y);
 wide_t [N-1:0] p; for (genvar i = 0; i < N; i++) always_ff @(posedge clk) if (en) p[i] <= mul(a[i], b[i]);
 for (genvar l = 0; l < $clog2(N); l++) begin : t localparam int M = N >> (l+1); wide_t [M-1:0] s; for (genvar i = 0; i < M; i++) if (l == 0) always_ff @(posedge clk) s[i] <= add(p[2*i], p[2*i+1]); else always_ff @(posedge clk) s[i] <= add(t[l-1].s[2*i], t[l-1].s[2*i+1]); end
 always_ff @(posedge clk) y <= rnd(add(t[$clog2(N)-1].s[0], '{s: acc.s, e: 10'(acc.e), m: {|acc.e, acc.m, 16'd0}}));
endmodule
