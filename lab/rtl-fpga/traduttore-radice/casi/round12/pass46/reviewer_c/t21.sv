package fp; typedef struct packed { logic s; logic [7:0] e; logic [22:0] m; } f32_t;
  localparam f32_t QNAN = '{s: 0, e: 8'hff, m: 23'h400000};
  function automatic logic [5:0] lzc48(logic [49:0] x); lzc48 = 6'd50; for (int i = 0; i < 50; i++) if (x[i]) lzc48 = 6'(49 - i); endfunction
endpackage
module c05 import fp::*; (input clk, rst_n, iv, input f32_t a, b, c, input [1:0] rm, output logic ov, output f32_t y, output logic [4:0] fl);
  typedef struct packed { logic s, sub, nan, inf, zero, isg, nv; logic signed [10:0] e; logic [23:0] ma, mb, mc; logic signed [10:0] d; f32_t c; logic [1:0] rm; } s1_t;
  s1_t p1; logic [2:0] v;
  logic az, bz, cz, ai, bi, ci, an, bn, cn; logic signed [10:0] ep;
  assign {az, bz, cz} = {a.e == 0, b.e == 0, c.e == 0}, {ai, bi, ci} = {&a.e && a.m == 0, &b.e && b.m == 0, &c.e && c.m == 0}, {an, bn, cn} = {&a.e && a.m != 0, &b.e && b.m != 0, &c.e && c.m != 0};
  assign ep = $signed({3'b0, a.e}) + $signed({3'b0, b.e}) - 11'sd127;
  always_ff @(posedge clk) if (iv) begin
    p1.s <= a.s ^ b.s; p1.sub <= a.s ^ b.s ^ c.s; p1.nan <= an | bn | cn | (ai & bz) | (az & bi) | ((ai | bi) & ci & (a.s ^ b.s ^ c.s)); p1.nv <= (ai & bz) | (az & bi);
    p1.inf <= ai | bi | ci; p1.zero <= az | bz; p1.isg <= ci ? c.s : a.s ^ b.s; p1.e <= ep; p1.ma <= {!az, a.m}; p1.mb <= {!bz, b.m}; p1.mc <= {!cz, cz ? 23'b0 : c.m}; p1.d <= ep - $signed({3'b0, c.e}); p1.c <= c; p1.rm <= rm;
  end
  logic [47:0] pr; logic [99:0] al; logic [76:0] big_, sm; logic st, swap; logic signed [10:0] e2; logic [77:0] sum; logic sg;
  s1_t p2; logic [77:0] s2; logic signed [10:0] e2r; logic sgr, str;
  always_comb begin
    pr = p1.zero ? 48'd0 : p1.ma * p1.mb; swap = p1.d < 0 || p1.zero; st = 0; al = '0;
    if (!swap) begin al = {2'b0, p1.mc, 74'b0} >> (p1.d > 76 ? 7'd76 : p1.d[6:0]); big_ = {2'b0, pr, 27'b0} ; sm = {al[99:24]} >> 0; st = |al[23:0]; e2 = p1.e; end
    else begin automatic logic signed [10:0] n; n = -p1.d; al = {1'b0, pr, 51'b0} >> (n > 76 ? 7'd76 : n[6:0]); big_ = {2'b0, p1.mc, 51'b0} << 1; sm = al[99:24]; st = |al[23:0]; e2 = $signed({3'b0, p1.c.e}); end
    sum = p1.sub ? {1'b0, big_} - {1'b0, sm} - 78'(st) : {1'b0, big_} + {1'b0, sm}; sg = swap ? p1.c.s : p1.s;
    if (sum[77]) begin sum = -sum; sg = !sg; end
  end
  always_ff @(posedge clk) begin p2 <= p1; s2 <= sum; e2r <= e2; sgr <= sg; str <= st; end
  logic [5:0] lz; logic [77:0] nr; logic signed [11:0] en; logic [24:0] rd; logic g, r, s, up; f32_t yn;
  always_comb begin
    lz = lzc48(s2[76:27]); nr = s2 << lz; en = 12'(e2r) + 12'sd2 - $signed({6'b0, lz}); {g, r, s} = {nr[52], nr[51], |nr[50:0] | str};
    case (p2.rm) 2'd0: up = g & (r | s | nr[53]); 2'd1: up = 0; 2'd2: up = !sgr & (g | r | s); default: up = sgr & (g | r | s); endcase
    rd = {1'b0, nr[76:53]} + 25'(up); if (rd[24]) begin rd >>= 1; en++; end
    fl = 0; yn = '{s: sgr, e: en[7:0], m: rd[22:0]};
    if (p2.nan) begin yn = QNAN; fl[4] = p2.nv; end else if (p2.inf) yn = '{p2.isg, 8'hff, 23'd0};
    else if (s2 == 0) yn = '0; else if (en >= 255) begin yn = '{sgr, 8'hff, 23'd0}; fl[2] = 1; end else if (en <= 0) begin yn = '{sgr, 8'd0, 23'd0}; fl[1] = 1; end else fl[0] = g | r | s;
  end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) {v, y} <= '0; else begin v <= {v[1:0], iv}; if (v[1]) y <= yn; end
  assign ov = v[2];
endmodule
module t21 #(parameter R = 8, C = 8) (input logic clk, rst_n, input logic [R-1:0] iv, input fp::f32_t [R-1:0] a, input fp::f32_t [C-1:0] w, input logic ld, output fp::f32_t [C-1:0] y, output logic [R-1:0][C-1:0] ov); // 8 x 8 fused multiply-add units, weights kept in the cell
  fp::f32_t ax [R][C+1], p [R+1][C], wq [R][C]; logic v [R][C+1]; for (genvar r = 0; r < R; r++) begin : gr assign ax[r][0] = a[r], v[r][0] = iv[r]; for (genvar c = 0; c < C; c++) begin : gc logic [4:0] fl; if (r == 0) begin : t assign p[0][c] = '0; end always_ff @(posedge clk) begin if (ld) wq[r][c] <= r == 0 ? w[c] : wq[(r + R - 1) % R][c]; ax[r][c+1] <= ax[r][c]; v[r][c+1] <= v[r][c]; end
    c05 u (.clk, .rst_n, .iv(v[r][c]), .a(ax[r][c]), .b(wq[r][c]), .c(p[r][c]), .rm(2'd0), .ov(ov[r][c]), .y(p[r+1][c]), .fl); end end
  for (genvar c = 0; c < C; c++) assign y[c] = p[R][c]; endmodule
