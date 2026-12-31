//C b02 clk=2
package noc_pkg; localparam int XW = 3, YW = 3, DW = 64, VC = 2; typedef enum logic [2:0] {L, N, E, S, W} dir_e;
 typedef struct packed { logic head, tail; logic [XW-1:0] dx; logic [YW-1:0] dy; logic [DW-1:0] data; } flit_t; endpackage
module vcfifo import noc_pkg::*; #(parameter D = 4)(input clk, rst_n, push, pop, input flit_t d, output flit_t q, output logic ne, output logic cr);
  flit_t m [D]; logic [$clog2(D):0] w, r; assign ne = w != r; assign q = m[r[$clog2(D)-1:0]];
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin w <= 0; r <= 0; cr <= 0; end else begin if (push) w <= w + 1; if (pop) r <= r + 1; cr <= pop; end
  always_ff @(posedge clk) if (push) m[w[$clog2(D)-1:0]] <= d;
endmodule
module router import noc_pkg::*; #(parameter int X = 0, Y = 0)(input clk, rst_n, input flit_t [4:0] fi, input logic [4:0][VC-1:0] vi, output logic [4:0][VC-1:0] co, output flit_t [4:0] fo, output logic [4:0][VC-1:0] vo, input logic [4:0][VC-1:0] ci);
  flit_t [4:0][VC-1:0] h; logic [4:0][VC-1:0] ne, pop; dir_e rt [5][VC]; dir_e lk [5][VC]; logic [4:0][VC-1:0][2:0] cred; logic [4:0][VC-1:0] busy; logic [4:0][2:0] rr; logic [4:0][3:0] g; logic [4:0] gv;
  function automatic dir_e xy(input flit_t f); if (f.dx > X) return E; else if (f.dx < X) return W; else if (f.dy > Y) return N; else if (f.dy < Y) return S; else return L; endfunction
  for (genvar p = 0; p < 5; p++) for (genvar v = 0; v < VC; v++) begin : gq
    vcfifo u(.clk, .rst_n, .push(vi[p][v]), .pop(pop[p][v]), .d(fi[p]), .q(h[p][v]), .ne(ne[p][v]), .cr(co[p][v]));
    assign rt[p][v] = h[p][v].head ? xy(h[p][v]) : lk[p][v];
    always_ff @(posedge clk or negedge rst_n) if (!rst_n) lk[p][v] <= L; else if (pop[p][v] & h[p][v].head) lk[p][v] <= rt[p][v];
  end
  always_comb begin
    pop = '0; g = '0; gv = '0;
    for (int o = 0; o < 5; o++) for (int k = 0; k < 5; k++) begin
      automatic int p = (int'(rr[o]) + k) % 5;
      for (int v = 0; v < VC; v++) if (!gv[o] && ne[p][v] && rt[p][v] == dir_e'(o) && cred[o][v] != 0 && (busy[o][v] ^ h[p][v].head)) begin gv[o] = 1; g[o] = {3'(p), 1'(v)}; end
    end
    for (int o = 0; o < 5; o++) if (gv[o]) pop[g[o][3:1]][g[o][0]] = 1;
  end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin rr <= '0; vo <= '0; busy <= '0; for (int o = 0; o < 5; o++) for (int v = 0; v < VC; v++) cred[o][v] <= 3'd4; end
    else for (int o = 0; o < 5; o++) begin
      vo[o] <= '0;
      if (gv[o]) begin vo[o][g[o][0]] <= 1; rr[o] <= rr[o] == 4 ? 0 : rr[o] + 1; if (h[g[o][3:1]][g[o][0]].head) busy[o][g[o][0]] <= 1; if (h[g[o][3:1]][g[o][0]].tail) busy[o][g[o][0]] <= 0; end
      for (int v = 0; v < VC; v++) cred[o][v] <= cred[o][v] - 3'(gv[o] && g[o][0] == v) + 3'(ci[o][v]);
    end
  always_ff @(posedge clk) for (int o = 0; o < 5; o++) if (gv[o]) fo[o] <= h[g[o][3:1]][g[o][0]];
endmodule
module b02 import noc_pkg::*; #(parameter int K = 2)(input clk, rst_n, input flit_t [K*K-1:0] fi, input logic [K*K-1:0][VC-1:0] vi, output logic [K*K-1:0][VC-1:0] co, output flit_t [K*K-1:0] fo, output logic [K*K-1:0][VC-1:0] vo, input logic [K*K-1:0][VC-1:0] ci);
  flit_t [K-1:0][K-1:0][4:0] i, o; logic [K-1:0][K-1:0][4:0][VC-1:0] iv, ov, ic, oc;
  for (genvar y = 0; y < K; y++) for (genvar x = 0; x < K; x++) begin : gr
    router #(.X(x), .Y(y)) r(.clk, .rst_n, .fi(i[y][x]), .vi(iv[y][x]), .co(oc[y][x]), .fo(o[y][x]), .vo(ov[y][x]), .ci(ic[y][x]));
    assign i[y][x][L] = fi[y*K+x], iv[y][x][L] = vi[y*K+x], co[y*K+x] = oc[y][x][L], fo[y*K+x] = o[y][x][L], vo[y*K+x] = ov[y][x][L], ic[y][x][L] = ci[y*K+x];
    if (x < K-1) assign i[y][x][E] = o[y][x+1][W], iv[y][x][E] = ov[y][x+1][W], ic[y][x][E] = oc[y][x+1][W]; else assign i[y][x][E] = '0, iv[y][x][E] = '0, ic[y][x][E] = '0;
    if (x > 0) assign i[y][x][W] = o[y][x-1][E], iv[y][x][W] = ov[y][x-1][E], ic[y][x][W] = oc[y][x-1][E]; else assign i[y][x][W] = '0, iv[y][x][W] = '0, ic[y][x][W] = '0;
    if (y < K-1) assign i[y][x][N] = o[y+1][x][S], iv[y][x][N] = ov[y+1][x][S], ic[y][x][N] = oc[y+1][x][S]; else assign i[y][x][N] = '0, iv[y][x][N] = '0, ic[y][x][N] = '0;
    if (y > 0) assign i[y][x][S] = o[y-1][x][N], iv[y][x][S] = ov[y-1][x][N], ic[y][x][S] = oc[y-1][x][N]; else assign i[y][x][S] = '0, iv[y][x][S] = '0, ic[y][x][S] = '0;
  end
endmodule
