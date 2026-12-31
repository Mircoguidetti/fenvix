// float multiply-add, bf16, hand written, with leading zero count, rounding to nearest even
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
module pe import fp::*; (input logic clk, rst_n, en, clr, input bf_t a, b, output bf_t ao, bo, acc);
  bf_t p;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin ao <= '0; bo <= '0; p <= '0; acc <= '0; end
    else begin if (en) begin ao <= a; bo <= b; p <= mul(a, b); end if (clr) acc <= '0; else if (en) acc <= add(acc, p); end
endmodule
module t import fp::*; #(parameter N = 16) (input logic clk, rst_n, en, clr, input bf_t [N-1:0] a, b, output bf_t [N-1:0][N-1:0] c);
  bf_t h [N][N+1]; bf_t v [N+1][N];
  for (genvar i = 0; i < N; i++) begin assign h[i][0] = a[i]; assign v[0][i] = b[i]; for (genvar j = 0; j < N; j++) pe u(.clk, .rst_n, .en, .clr, .a(h[i][j]), .b(v[i][j]), .ao(h[i][j+1]), .bo(v[i+1][j]), .acc(c[i][j])); end
endmodule
