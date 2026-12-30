// allocator with grants in arrays of bits, read back, folded path, 24x24, two iterations iSLIP, functions
package al; parameter int N = 32; typedef logic [$clog2(N)-1:0] id_t; 
 function automatic id_t rrpick(input logic [N-1:0] r, input id_t p); logic [2*N-1:0] d; d = {r, r} >> p; rrpick = '0;
  for (int i = N-1; i >= 0; i--) if (d[i]) rrpick = (int'(p) + i >= N) ? id_t'(int'(p) + i - N) : id_t'(int'(p) + i); endfunction endpackage
module c01b import al::*; (input logic clk, rst, input logic [N-1:0][N-1:0] rq, output logic [N-1:0][N-1:0] gr, output logic [N-1:0] busy);
  id_t gp [N], ap [N]; logic g [N][N]; logic a [N][N]; logic mi [N], mo [N]; id_t t;
  always_comb begin logic [N-1:0] v; g = '{default: 0}; a = '{default: 0}; mi = '{default: 0}; mo = '{default: 0}; t = 0;
    for (int it = 0; it < 2; it++) begin
      for (int o = 0; o < N; o++) begin for (int i = 0; i < N; i++) v[i] = rq[i][o] && !mi[i]; if (!mo[o] && |v) begin t = rrpick(v, gp[o]); g[o][t] = 1; end end
      for (int i = 0; i < N; i++) begin for (int o = 0; o < N; o++) v[o] = g[o][i] && !mi[i] && !mo[o]; if (|v) begin t = rrpick(v, ap[i]); a[i][t] = 1; mi[i] = 1; mo[t] = 1; end end
      for (int o = 0; o < N; o++) if (!mo[o]) for (int i = 0; i < N; i++) g[o][i] = 0;
    end
    for (int i = 0; i < N; i++) for (int o = 0; o < N; o++) gr[i][o] = a[i][o];
    for (int i = 0; i < N; i++) busy[i] = mi[i];
  end
  always_ff @(posedge clk) if (rst) begin foreach (gp[i]) begin gp[i] <= '0; ap[i] <= '0; end end else
    for (int i = 0; i < N; i++) for (int o = 0; o < N; o++) if (gr[i][o]) begin ap[i] <= o == N-1 ? '0 : id_t'(o+1); gp[o] <= i == N-1 ? '0 : id_t'(i+1); end
endmodule
