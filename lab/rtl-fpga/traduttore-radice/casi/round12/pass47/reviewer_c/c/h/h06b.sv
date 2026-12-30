// credit based NoC router, 5 ports, 4 VC, separable allocator with grants in arrays of bits
package noc; parameter int P = 5, V = 4, W = 64, D = 4;
 typedef enum logic [2:0] {N, E, S, WW, L} dir_e;
 typedef struct packed {logic head, tail; logic [1:0] vc; logic [3:0] dx, dy; logic [W-11:0] pl;} flit_t;
 function automatic dir_e route(input logic [3:0] dx, dy, x, y);
   if (dx > x) return E; if (dx < x) return WW; if (dy > y) return N; if (dy < y) return S; return L; endfunction
endpackage
module rt import noc::*; (input logic clk, rst, input logic [3:0] x, y, input flit_t in_f [P], input logic in_v [P], output logic [P-1:0][V-1:0] cr_o,
  output flit_t out_f [P], output logic out_v [P], input logic [P-1:0][V-1:0] cr_i);
  flit_t mem [P][V][D]; logic [1:0] wp [P][V], rp [P][V]; logic [2:0] cnt [P][V], cred [P][V];
  logic [P-1:0][V-1:0][P-1:0] rq; logic g [P][V][P]; logic [P-1:0] ob; logic [1:0] rr [P]; logic [2:0] ro [P]; flit_t hd [P][V]; dir_e dir [P][V]; logic lock [P][V]; logic [2:0] lo [P][V];
  always_comb for (int p = 0; p < P; p++) for (int v = 0; v < V; v++) begin
    hd[p][v] = mem[p][v][rp[p][v]]; dir[p][v] = hd[p][v].head ? route(hd[p][v].dx, hd[p][v].dy, x, y) : dir_e'(lo[p][v]);
    rq[p][v] = '0; if (cnt[p][v] != 0 && dir[p][v] < P && cred[dir[p][v]][v] != 0) rq[p][v][dir[p][v]] = 1'b1; end
  always_comb begin
    logic done; logic [2:0] pp; logic [1:0] vv; logic [P-1:0] used;
    g = '{default: '0}; used = '0;
    for (int o = 0; o < P; o++) begin done = 0;
      for (int i = 0; i < P; i++) begin pp = 3'((int'(ro[o]) + i) % P);
        for (int k = 0; k < V; k++) begin vv = 2'(rr[pp] + k);
          if (!done && !used[pp] && rq[pp][vv][o]) begin g[pp][vv][o] = 1; done = 1; used[pp] = 1; end end end end
  end
  always_comb begin for (int o = 0; o < P; o++) begin out_v[o] = 0; out_f[o] = '0; for (int p = 0; p < P; p++) for (int v = 0; v < V; v++) if (g[p][v][o]) begin out_v[o] = 1; out_f[o] = hd[p][v]; out_f[o].vc = 2'(v); end end
    for (int p = 0; p < P; p++) for (int v = 0; v < V; v++) begin cr_o[p][v] = 0; for (int o = 0; o < P; o++) cr_o[p][v] |= g[p][v][o]; end end
  always_ff @(posedge clk) if (rst) begin
      for (int p = 0; p < P; p++) begin rr[p] <= 0; ro[p] <= 0; for (int v = 0; v < V; v++) begin wp[p][v] <= 0; rp[p][v] <= 0; cnt[p][v] <= 0; cred[p][v] <= D; lo[p][v] <= 0; end end end
    else for (int p = 0; p < P; p++) begin
      if (in_v[p]) begin mem[p][in_f[p].vc][wp[p][in_f[p].vc]] <= in_f[p]; wp[p][in_f[p].vc] <= wp[p][in_f[p].vc] + 1; end
      if (out_v[p]) ro[p] <= ro[p] == P - 1 ? 0 : ro[p] + 1;
      if (|cr_o[p]) rr[p] <= rr[p] + 1;
      for (int v = 0; v < V; v++) begin
        if (cr_o[p][v]) begin rp[p][v] <= rp[p][v] + 1; if (hd[p][v].head) lo[p][v] <= dir[p][v]; end
        cnt[p][v] <= cnt[p][v] + 3'(in_v[p] && in_f[p].vc == v) - 3'(cr_o[p][v]);
        cred[p][v] <= cred[p][v] + 3'(cr_i[p][v]) - 3'(out_v[p] && out_f[p].vc == v);
      end end
endmodule

module h06b import noc::*; #(parameter int X = 4, Y = 4) (input logic clk, rst, input flit_t i_f [X*Y], input logic [X*Y-1:0] i_v, output logic [X*Y-1:0][V-1:0] i_c, output flit_t o_f [X*Y], output logic [X*Y-1:0] o_v, input logic [X*Y-1:0][V-1:0] o_c);
  flit_t fi [X*Y][P], fo [X*Y][P]; logic vi [X*Y][P], vo [X*Y][P]; logic [P-1:0][V-1:0] ci [X*Y], co [X*Y];
  for (genvar y = 0; y < Y; y++) for (genvar x = 0; x < X; x++) begin : g localparam int I = y*X + x;
    rt u (.clk, .rst, .x(4'(x)), .y(4'(y)), .in_f(fi[I]), .in_v(vi[I]), .cr_o(co[I]), .out_f(fo[I]), .out_v(vo[I]), .cr_i(ci[I]));
    assign fi[I][4] = i_f[I], vi[I][4] = i_v[I], i_c[I] = co[I][4], o_f[I] = fo[I][4], o_v[I] = vo[I][4], ci[I][4] = o_c[I];
    if (y < Y-1) assign fi[I][0] = fo[I+X][2], vi[I][0] = vo[I+X][2], ci[I][0] = co[I+X][2]; else assign fi[I][0] = '0, vi[I][0] = 0, ci[I][0] = '0;
    if (y > 0) assign fi[I][2] = fo[I-X][0], vi[I][2] = vo[I-X][0], ci[I][2] = co[I-X][0]; else assign fi[I][2] = '0, vi[I][2] = 0, ci[I][2] = '0;
    if (x < X-1) assign fi[I][1] = fo[I+1][3], vi[I][1] = vo[I+1][3], ci[I][1] = co[I+1][3]; else assign fi[I][1] = '0, vi[I][1] = 0, ci[I][1] = '0;
    if (x > 0) assign fi[I][3] = fo[I-1][1], vi[I][3] = vo[I-1][1], ci[I][3] = co[I-1][1]; else assign fi[I][3] = '0, vi[I][3] = 0, ci[I][3] = '0; end
endmodule
