//C m02 clk=2
// NoC router core: 5 ports, V virtual channels, separable VC allocation and switch allocation with loops and `found` flags, wormhole
package np; localparam int P = 5, V = 4, L = $clog2(P*V); typedef struct packed { logic h, t; logic [2:0] o; logic [63:0] d; } f_t; endpackage
module m01 import np::*; (input clk, rst_n, input logic [P-1:0][V-1:0] ne, input f_t [P-1:0][V-1:0] f, output logic [P-1:0][V-1:0] pop, output f_t [P-1:0] o, output logic [P-1:0] ov, output logic [P-1:0][$clog2(V)-1:0] oc, input [P-1:0][V-1:0] cr);
  logic [P-1:0][V-1:0] act, vb; logic [P-1:0][V-1:0][2:0] op; logic [P-1:0][V-1:0][$clog2(V)-1:0] ovc; logic [P-1:0][V-1:0][2:0] c; logic [P-1:0][V-1:0][L-1:0] vp; logic [P-1:0][L-1:0] sp; logic [P-1:0][$clog2(V)-1:0] ip;
  logic [P-1:0][V-1:0] gv; logic [P-1:0][V-1:0][$clog2(V)-1:0] gc; logic [P-1:0][V-1:0] nv; logic [P-1:0] si; logic [P-1:0][$clog2(V)-1:0] sc; logic [P-1:0] so; logic [P-1:0][2:0] sf; logic f1;
  always_comb begin
    gv = '0; gc = '0; nv = vb;
    for (int x = 0; x < P; x++) for (int y = 0; y < V; y++) if (!vb[x][y]) begin
      f1 = 0;
      for (int k = 0; k < P*V; k++) begin automatic int n = (int'(vp[x][y]) + k) % (P*V); automatic int i = n / V, j = n % V;
        if (!f1 && ne[i][j] && !act[i][j] && f[i][j].h && f[i][j].o == x && !gv[i][j]) begin f1 = 1; gv[i][j] = 1; gc[i][j] = $clog2(V)'(y); nv[x][y] = 1; end end end
    si = '0; sc = '0; so = '0; sf = '0; pop = '0;
    for (int i = 0; i < P; i++) for (int k = 0; k < V; k++) begin automatic logic [$clog2(V)-1:0] j = ip[i] + $clog2(V)'(k); if (!si[i] && act[i][j] && ne[i][j] && c[op[i][j]][ovc[i][j]] != 0) begin si[i] = 1; sc[i] = j; end end
    for (int x = 0; x < P; x++) for (int k = 0; k < P; k++) begin automatic int i = (int'(sp[x]) + k) % P; if (!so[x] && si[i] && op[i][sc[i]] == x) begin so[x] = 1; sf[x] = 3'(i); pop[i][sc[i]] = 1; end end
  end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin act <= '0; vb <= '0; c <= {P*V{3'd4}}; vp <= '0; sp <= '0; ip <= '0; ov <= '0; op <= '0; ovc <= '0; end else begin
    vb <= nv; ov <= so;
    for (int i = 0; i < P; i++) for (int j = 0; j < V; j++) begin if (gv[i][j]) begin act[i][j] <= 1; op[i][j] <= f[i][j].o; ovc[i][j] <= gc[i][j]; end if (cr[i][j]) c[i][j] <= c[i][j] + 1; if (!vb[i][j] && nv[i][j]) vp[i][j] <= vp[i][j] == P*V-1 ? '0 : vp[i][j] + 1; end
    for (int x = 0; x < P; x++) if (so[x]) begin automatic logic [$clog2(V)-1:0] v = sc[sf[x]]; sp[x] <= sp[x] == P-1 ? '0 : sp[x] + 1; ip[sf[x]] <= v + 1; if (!cr[x][ovc[sf[x]][v]]) c[x][ovc[sf[x]][v]] <= c[x][ovc[sf[x]][v]] - 1; else c[x][ovc[sf[x]][v]] <= c[x][ovc[sf[x]][v]]; if (f[sf[x]][v].t) begin act[sf[x]][v] <= 0; vb[x][ovc[sf[x]][v]] <= 0; end end
  end
  always_ff @(posedge clk) for (int x = 0; x < P; x++) if (so[x]) begin o[x] <= f[sf[x]][sc[sf[x]]]; oc[x] <= ovc[sf[x]][sc[sf[x]]]; end
endmodule
module m02 import np::*; #(parameter K = 4)(input clk, rst_n, input logic [K-1:0][P-1:0][V-1:0] ne, input f_t [K-1:0][P-1:0][V-1:0] f, output logic [K-1:0][P-1:0][V-1:0] pop, output f_t [K-1:0][P-1:0] o, output logic [K-1:0][P-1:0] ov, output logic [K-1:0][P-1:0][$clog2(V)-1:0] oc, input [K-1:0][P-1:0][V-1:0] cr);
  for (genvar k = 0; k < K; k++) begin : r m01 u(clk, rst_n, ne[k], f[k], pop[k], o[k], ov[k], oc[k], cr[k]); end
endmodule
