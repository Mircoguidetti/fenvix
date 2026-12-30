module fma16(input logic clk, input logic [15:0] a, b, c, input logic v, output logic [15:0] y, output logic vo);
 // half precision, flush to zero
 logic sa, sb, sc; logic [4:0] ea, eb, ec; logic [10:0] ma, mb, mc; logic signed [7:0] ep, eo; logic [21:0] mp; logic sp;
 logic [47:0] big, sm, sum; logic signed [8:0] d; logic [5:0] lz; logic s1, s2; logic [47:0] nrm; logic [11:0] rnd; logic v1; logic signed [8:0] er; logic zero;
 always_comb begin {sa, ea} = a[15:10]; {sb, eb} = b[15:10]; {sc, ec} = c[15:10]; ma = ea == 0 ? 0 : {1'b1, a[9:0]}; mb = eb == 0 ? 0 : {1'b1, b[9:0]}; mc = ec == 0 ? 0 : {1'b1, c[9:0]}; 
  mp = ma * mb; sp = sa ^ sb; ep = $signed({3'b0, ea}) + $signed({3'b0, eb}) - 8'sd15; d = ep - $signed({4'b0, ec}); end
 logic [47:0] pa, ca; logic signed [8:0] emax;
 always_ff @(posedge clk) begin v1 <= v; if (v) begin
   if (d >= 0) begin pa <= {2'b0, mp, 24'b0}; ca <= d > 40 ? 48'b0 : {3'b0, mc, 34'b0} >> d; emax <= 9'(ep); end
   else begin pa <= -d > 40 ? 48'b0 : {2'b0, mp, 24'b0} >> -d; ca <= {3'b0, mc, 34'b0}; emax <= $signed({4'b0, ec}); end s1 <= sp; s2 <= sc; end end
 always_comb begin if (s1 == s2) begin sum = pa + ca; eo = s1; end else if (pa >= ca) begin sum = pa - ca; eo = s1; end else begin sum = ca - pa; eo = s2; end
  lz = 48; for (int i = 0; i < 48; i++) if (sum[i]) lz = 6'(47 - i); nrm = sum << lz; er = emax + 9'sd3 - $signed({3'b0, lz}); zero = sum == 0; 
  rnd = {1'b0, nrm[47:37]} + 12'(nrm[36] & (nrm[37] | (|nrm[35:0]))); if (rnd[11]) begin er = er + 1; rnd = rnd >> 1; end end
 always_ff @(posedge clk) begin vo <= v1; if (v1) y <= zero || er <= 0 ? {eo[0], 15'b0} : er >= 31 ? {eo[0], 5'h1f, 10'b0} : {eo[0], er[4:0], rnd[9:0]}; end
endmodule
module vsram #(parameter int B = 4, D = 16)(input logic clk, input logic [1:0] ce, we, input logic [1:0][3:0] ad, input logic [1:0][B-1:0] be, input logic [1:0][B-1:0][7:0] wd, output logic [1:0][B-1:0][7:0] rd);
 logic [B-1:0][7:0] m [D];
 for (genvar p = 0; p < 2; p++) always_ff @(posedge clk) if (ce[p]) begin if (we[p]) begin for (int b = 0; b < B; b++) if (be[p][b]) m[ad[p]][b] <= wd[p][b]; end else rd[p] <= m[ad[p]]; end
endmodule
interface vr #(int W = 8)(input logic clk); logic v, r; logic [W-1:0] d; modport s(output v, d, input r); modport m(input v, d, output r); function automatic logic fire(); return v & r; endfunction endinterface
module skid #(int W = 8)(input logic clk, rst_n, vr.m i, vr.s o); logic full; logic [W-1:0] h; assign i.r = !full; assign o.v = i.v | full; assign o.d = full ? h : i.d;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) full <= 0; else if (i.v && i.r && !o.r) begin full <= 1; h <= i.d; end else if (o.r) full <= 0; endmodule
module pipe(input logic clk, rst_n, input logic iv, output logic ir, input logic [11:0] id, output logic ov, input logic or_, output logic [11:0] od);
 vr #(12) c [4] (clk); assign c[0].v = iv, c[0].d = id, ir = c[0].r; for (genvar g = 0; g < 3; g++) skid #(12) u(clk, rst_n, c[g], c[g+1]); assign ov = c[3].v, od = c[3].d, c[3].r = or_; endmodule
module gck(input logic clk, en, te, output logic g); logic l; always_latch if (!clk) l = en | te; assign g = clk & l; endmodule
module pe(input logic clk, rst_n, input logic signed [7:0] a, w, input logic signed [19:0] s, input logic ld, en, output logic signed [7:0] ao, output logic signed [19:0] so);
 logic signed [7:0] k [2]; logic b; wire g; gck u(clk, en | ld, 1'b0, g); always_ff @(posedge g or negedge rst_n) if (!rst_n) begin k <= '{default: '0}; b <= 0; ao <= 0; so <= 0; end else begin if (ld) begin k[!b] <= w; b <= !b; end if (en) begin ao <= a; so <= s + 20'(a * k[b]); end end endmodule
module sa(input logic clk, rst_n, ld, en, input logic signed [2:0][7:0] a, w, output logic signed [2:0][19:0] y);
 wire signed [7:0] h [3][4]; wire signed [19:0] v [4][3]; for (genvar r = 0; r < 3; r++) begin : R assign h[r][0] = a[r]; assign v[0][r] = 0; assign y[r] = v[3][r]; for (genvar c = 0; c < 3; c++) begin : C pe p(clk, rst_n, h[r][c], w[c], v[r][c], ld, en, h[r][c+1], v[r+1][c]); end end endmodule
