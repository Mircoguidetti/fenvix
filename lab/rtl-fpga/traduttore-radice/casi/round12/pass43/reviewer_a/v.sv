package pv; typedef struct packed {logic v, done; logic [5:0] rd; logic [31:0] res; logic [2:0] ex;} rob_t; typedef struct packed {logic v; logic [8:0] h, u; logic [31:0] s;} pe_t; endpackage
module v1 import pv::*; (input clk, rst, flush, input [3:0] al, wb, cm, input [3:0][5:0] ard, input [3:0][6:0] wi, input [3:0][31:0] wr, output rob_t [3:0] o, output logic [7:0] cnt);
 rob_t q [128], n [128]; logic [6:0] h, t, hn, tn; logic [7:0] c, cn;
 always_comb begin hn=h; tn=t; cn=c; for (int i=0;i<128;i++) begin n[i].v = q[i].v; n[i].done = q[i].done; n[i].rd = q[i].rd; n[i].res = q[i].res; n[i].ex = q[i].ex; if (flush) n[i].v = 0; end
  for (int p=0;p<4;p++) if (wb[p]) begin n[wi[p]].done = n[wi[p]].v; n[wi[p]].res = wr[p]; if (wr[p]==0) n[wi[p]].ex[0] = 1; end
  for (int p=0;p<4;p++) if (cm[p] && n[hn].v && n[hn].done) begin n[hn].v = 0; hn++; cn--; end
  for (int p=0;p<4;p++) if (al[p]) begin n[tn] = '{v:1, done:0, rd:ard[p], res:0, ex:0}; tn++; cn++; end end
 always_ff @(posedge clk or posedge rst) if (rst) begin for (int i=0;i<128;i++) q[i] <= '0; h<=0; t<=0; c<=0; end else begin q<=n; h<=hn; t<=tn; c<=cn; end
 for (genvar i=0;i<4;i++) assign o[i] = q[7'(h+i)]; assign cnt = c; endmodule
module v2 import pv::*; (input clk, rst, en, clr, input [63:0][7:0] a, w, input [5:0] r, c, output logic [31:0] y); pe_t q[64][64], d[64][64];
 always_comb for (int i=0;i<64;i++) for (int j=0;j<64;j++) begin if (clr) d[i][j] = '0; else begin d[i][j].v = q[i][j].v; d[i][j].h = q[i][j].h; d[i][j].u = q[i][j].u; d[i][j].s = q[i][j].s; if (en) begin d[i][j].v = 1; d[i][j].h = j==0 ? 9'(a[i]) : q[i][j-1].h; if (i==0) d[i][j].u = 9'(w[j]); else d[i][j].u = q[i-1][j].u; d[i][j].s = d[i][j].s + d[i][j].h*d[i][j].u; end end end
 always_ff @(posedge clk) if (rst) for (int i=0;i<64;i++) for (int j=0;j<64;j++) q[i][j] <= '0; else q <= d; assign y = q[r][c].s; endmodule
module v3(input clk, input [2047:0][7:0] d, input [2047:0] m, output logic [2047:0][7:0] q, output logic [15:0] s); logic [2047:0][7:0] v; // relu + bias + clip in one pass, reads back, with a function
 function automatic [7:0] f(input signed [7:0] x, input signed [7:0] b); logic signed [8:0] t; t = x + b; if (t<0) return 0; if (t>100) return 100; return t[7:0]; endfunction
 always_comb begin s=0; for (int i=0;i<2048;i++) begin if (m[i]) v[i] = f(d[i], 8'(i)); else begin v[i] = d[i]; if (d[i][7]) v[i][7:4] = '1; end if (i>0 && v[i-1]==v[i]) v[i][0] = ~v[i][0]; s = s + 16'(v[i]); end end always_ff @(posedge clk) q <= v; endmodule
module v4(input clk, rst, input [255:0] we, input [255:0][31:0] d, input [7:0] ra, output [31:0] y); logic [255:0][31:0] m; for (genvar i=0;i<256;i++) always_ff @(posedge clk) if (rst) m[i] <= 0; else if (we[i]) for (int b=0;b<4;b++) m[i][8*b+:8] <= d[i][8*b+:8] ^ m[i][8*((b+1)%4)+:8]; assign y=m[ra]; endmodule
module v5(input clk, input [15:0] we, input [15:0][7:0] wa, input [15:0][63:0] wd, input [15:0][7:0] be, input [7:0] ra, output logic [63:0] y); logic [63:0] m [256]; for (genvar p=0;p<16;p++) always_ff @(posedge clk) if (we[p]) for (int b=0;b<8;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][8*b+:8]; assign y=m[ra]; endmodule
module v6(input clk, rst, input [1023:0] in, output logic [1023:0] st, output logic [63:0] c); logic [1023:0] n; always_comb begin for (int i=0;i<1024;i++) begin n[i] = st[i] ^ in[i]; if (i>=64) n[i] = n[i] ^ n[i-64]; if (i>=1) n[i] = n[i] ^ (n[i-1] & st[i]); end c = n[63:0] ^ n[1023:960]; end always_ff @(posedge clk) if (rst) st<='1; else st<=n; endmodule
