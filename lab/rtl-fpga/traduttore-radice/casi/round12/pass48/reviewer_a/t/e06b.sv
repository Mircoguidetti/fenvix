// 64 bf16 adders in a tree, with the package of the multiply-add
package fp; 
  typedef struct packed {logic s; logic [7:0] e; logic [6:0] m;} bf_t;
  function automatic logic [4:0] lzc(input logic [23:0] x); lzc = 24; for (int i = 0; i < 24; i++) if (x[i]) lzc = 5'(23 - i); endfunction
  function automatic bf_t mul(input bf_t a, b);
    logic [15:0] p; logic signed [9:0] e; bf_t r;
    p = {1'b1, a.m} * {1'b1, b.m}; e = $signed({2'b0, a.e}) + $signed({2'b0, b.e}) - 10'sd127;
    if (p[15]) e = e + 1; else p = p << 1;
    r.s = a.s ^ b.s; r.m = p[14:8] + 7'(p[7] & (|p[6:0] | p[8])); 
    if (a.e == 0 || b.e == 0 || e <= 0) begin r.e = 0; r.m = 0; end else if (e >= 255) begin r.e = '1; r.m = 0; end else r.e = e[7:0];
    return r;
  endfunction
  function automatic bf_t add(input bf_t a, b);
    bf_t x, y, r; logic [23:0] mx, my; logic [24:0] s; logic [4:0] z; logic [7:0] d; logic sticky;
    {x, y} = (a[14:0] >= b[14:0]) ? {a, b} : {b, a};
    d = x.e - y.e; mx = {1'b1, x.m, 16'b0}; my = y.e == 0 ? 0 : {1'b1, y.m, 16'b0}; sticky = |(my & ~(24'hffffff << d)); my = my >> d; my[0] |= sticky;
    s = x.s == y.s ? {1'b0, mx} + {1'b0, my} : {1'b0, mx} - {1'b0, my};
    if (s[24]) begin r.e = x.e + 1; r.m = s[23:17]; r.s = x.s; if (s[16] & (|s[15:0] | s[17])) {r.e, r.m} = {r.e, r.m} + 1; end
    else begin z = lzc(s[23:0]); s[23:0] = s[23:0] << z; if (z == 24 || x.e <= z) r = '0; else begin r.e = x.e - z; r.m = s[22:16]; r.s = x.s; if (s[15] & (|s[14:0] | s[16])) {r.e, r.m} = {r.e, r.m} + 1; end end
    return r;
  endfunction
endpackage
module t import fp::*; #(N=512)(input logic clk, input bf_t [N-1:0] a, b, output bf_t y); bf_t p [N]; always_ff @(posedge clk) for (int i = 0; i < N; i++) p[i] <= mul(a[i], b[i]);
 bf_t s [$clog2(N)+1][N]; always_comb for (int i = 0; i < N; i++) s[0][i] = p[i]; always_ff @(posedge clk) for (int l = 0; l < $clog2(N); l++) for (int i = 0; i < (N >> (l + 1)); i++) s[l+1][i] <= add(s[l][2*i], s[l][2*i+1]); assign y = s[$clog2(N)][0]; endmodule
