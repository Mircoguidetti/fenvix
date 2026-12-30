// fp16 multiply-add in pieces: leading zeros, sticky, normalisation
module lzc #(parameter N = 24)(input logic [N-1:0] x, output logic [$clog2(N+1)-1:0] n); always_comb begin n = N; for (int i = 0; i < N; i++) if (x[i]) n = N-1-i; end endmodule
module fma16(input logic clk, input logic [15:0] a, b, c, input logic neg, output logic [15:0] r, output logic inx, ovf);
  logic sa, sc; logic [4:0] ea, eb, ec; logic [10:0] ma, mb, mc;
  always_comb begin ea = a[14:10]; eb = b[14:10]; ec = c[14:10]; ma = {|ea, a[9:0]}; mb = {|eb, b[9:0]}; mc = {|ec, c[9:0]}; sa = a[15] ^ b[15] ^ neg; sc = c[15]; end
  logic [21:0] mp; logic signed [7:0] ep, d; logic [35:0] x, y, s; logic st, ss; logic signed [7:0] em;
  always_comb begin
    mp = ma * mb; ep = 8'(ea) + 8'(eb) - 8'sd15 + 8'(ea == 0) + 8'(eb == 0); d = ep - 8'(ec) - 8'(ec == 0);
    st = 0; x = {2'b0, mp, 12'b0}; y = {4'b0, mc, 21'b0};
    if (d >= 0) begin em = ep; for (int i = 0; i < 36; i++) if (i < d) st |= y[i]; y = d > 35 ? '0 : y >> d[5:0]; end
    else begin em = ep - d; for (int i = 0; i < 36; i++) if (i < -d) st |= x[i]; x = -d > 35 ? '0 : x >> (-d); end
    if (sa == sc) begin s = x + y; ss = sa; end else if (x >= y) begin s = x - y - 36'(st && d >= 0); ss = sa; end else begin s = y - x - 36'(st && d < 0); ss = sc; end
  end
  logic [35:0] s1; logic ss1, st1; logic signed [7:0] em1; logic [5:0] lz; logic [35:0] nm; logic signed [8:0] en_; logic [11:0] rm; logic gb, rb;
  always_ff @(posedge clk) begin s1 <= s; ss1 <= ss; st1 <= st; em1 <= em; end
  lzc #(36) z(.x(s1), .n(lz));
  always_comb begin
    en_ = em1 + 9'sd2 - $signed({3'b0, lz}); nm = s1 << lz; gb = nm[24]; rb = |nm[23:0] | st1; 
    if (en_ <= 0) begin nm = s1 << (em1 + 1 > 0 ? 6'(em1 + 1) : 6'd0); gb = nm[24]; rb = |nm[23:0] | st1; en_ = 0; end
    rm = {1'b0, nm[35:25]} + 12'(gb & (rb | nm[25])); inx = gb | rb; ovf = 0;
    if (rm[11]) begin en_ = en_ + 1; rm = rm >> 1; end
    if (en_ >= 31) begin r = {ss1, 5'h1f, 10'b0}; ovf = 1; end else if (s1 == 0) r = 0; else r = {ss1, en_ == 0 ? {4'b0, rm[10]} : en_[4:0], rm[9:0]};
  end
endmodule
