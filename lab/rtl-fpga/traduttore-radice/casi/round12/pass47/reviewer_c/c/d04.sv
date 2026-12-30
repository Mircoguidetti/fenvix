// tensor memory: 16 banks x 512 x 256 bits, 2 clients through interface arrays, transposer 32x32
interface tm_if #(parameter int A = 13, D = 256); logic en, we; logic [A-1:0] a; logic [D-1:0] wd, rd; logic [D/8-1:0] be; logic gnt, rv; modport c (output en, we, a, wd, be, input rd, gnt, rv); modport s (input en, we, a, wd, be, output rd, gnt, rv); endinterface
module tm_bank #(parameter int A = 9, D = 256) (input logic clk, en, we, input logic [A-1:0] a, input logic [D-1:0] d, input logic [D/8-1:0] be, output logic [D-1:0] q); logic [D-1:0] m [1 << A]; always_ff @(posedge clk) if (en) begin if (we) for (int i = 0; i < D/8; i++) if (be[i]) m[a][8*i+:8] <= d[8*i+:8]; q <= m[a]; end endmodule
module tm_x #(parameter int C = 2, B = 16) (input logic clk, rst_n, tm_if.s p [C]);
  logic [C-1:0] en, we, g, v; logic [C-1:0][12:0] a; logic [C-1:0][255:0] wd; logic [C-1:0][31:0] be; logic [B-1:0] be_en, be_we; logic [B-1:0][8:0] ba; logic [B-1:0][255:0] bd, bq; logic [B-1:0][31:0] bb; logic [C-1:0][3:0] sq; logic last;
  for (genvar i = 0; i < C; i++) begin assign en[i] = p[i].en, we[i] = p[i].we, a[i] = p[i].a, wd[i] = p[i].wd, be[i] = p[i].be, p[i].gnt = g[i], p[i].rv = v[i], p[i].rd = bq[sq[i]]; end
  always_comb begin be_en = '0; be_we = '0; ba = '0; bd = '0; bb = '0; g = '0; for (int k = 0; k < C; k++) begin automatic int c = last ? k : C - 1 - k; if (en[c] && !be_en[a[c][3:0]]) begin g[c] = 1; be_en[a[c][3:0]] = 1; be_we[a[c][3:0]] = we[c]; ba[a[c][3:0]] = a[c][12:4]; bd[a[c][3:0]] = wd[c]; bb[a[c][3:0]] = be[c]; end end end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin v <= '0; sq <= '0; last <= 0; end else begin v <= g & ~we; for (int i = 0; i < C; i++) if (g[i]) sq[i] <= a[i][3:0]; if (&en) last <= !last; end
  for (genvar b = 0; b < B; b++) begin : gb tm_bank u (.clk, .en(be_en[b]), .we(be_we[b]), .a(ba[b]), .d(bd[b]), .be(bb[b]), .q(bq[b])); end
endmodule
module d04 (input logic clk, rst_n, input logic [1:0] en, we, input logic [1:0][12:0] a, input logic [1:0][255:0] wd, input logic [1:0][31:0] be, output logic [1:0] g, v, output logic [1:0][255:0] rd, input logic tsh, output logic [255:0] tq);
  tm_if t [2] (); tm_x u (.clk, .rst_n, .p(t)); logic [31:0][31:0][7:0] tb; logic dir;
  for (genvar i = 0; i < 2; i++) begin assign t[i].en = en[i], t[i].we = we[i], t[i].a = a[i], t[i].wd = wd[i], t[i].be = be[i], g[i] = t[i].gnt, v[i] = t[i].rv, rd[i] = t[i].rd; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin dir <= 0; tb <= '0; end else begin if (tsh) dir <= !dir; if (v[0]) for (int r = 0; r < 32; r++) for (int c = 0; c < 32; c++) if (dir) tb[r][c] <= r == 31 ? rd[0][8*c+:8] : tb[r+1][c]; else tb[r][c] <= c == 31 ? rd[0][8*r+:8] : tb[r][c+1]; end
  always_comb for (int i = 0; i < 32; i++) tq[8*i+:8] = dir ? tb[0][i] : tb[i][0];
endmodule
