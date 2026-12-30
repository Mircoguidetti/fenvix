// tile scheduler: dependency matrix 48x48 packed, dispatch oldest first, wake on completion, credit classes, one always_ff with functions
package ts; parameter int N = 48, F = 4; typedef struct packed {logic v, i; logic [1:0] c; logic [N-1:0] dep; logic [15:0] op;} t_t; function automatic logic [5:0] first(input logic [N-1:0] x); for (int i = 0; i < N; i++) if (x[i]) return 6'(i); return '1; endfunction endpackage
module r03 import ts::*; (input logic clk, rst_n, pv, input logic [1:0] pc, input logic [15:0] po, input logic [N-1:0] pd, output logic pr, output logic [F-1:0] iv, output logic [F-1:0][5:0] id, output logic [F-1:0][15:0] op, input logic [F-1:0] dn, input logic [F-1:0][5:0] di);
  t_t e [N]; logic [3:0] cr [F]; logic [N-1:0][N-1:0] age; logic [N-1:0] val, rdy; logic [5:0] fr; 
  always_comb begin foreach (e[i]) begin val[i] = e[i].v; rdy[i] = e[i].v && !e[i].i && e[i].dep == '0; end fr = first(~val); pr = fr != '1;
    for (int f = 0; f < F; f++) begin automatic logic [N-1:0] c = '0; for (int i = 0; i < N; i++) c[i] = rdy[i] && e[i].c == 2'(f) && cr[f] != 0; for (int i = 0; i < N; i++) if (c[i] && (c & age[i]) != 0) c[i] = 0; id[f] = first(c); iv[f] = |c; op[f] = iv[f] ? e[id[f]].op : '0; end end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin foreach (e[i]) e[i] <= '0; foreach (cr[i]) cr[i] <= 4'd8; age <= '0; end else begin
    if (pv && pr) begin automatic logic [N-1:0] d = pd & val; for (int f = 0; f < F; f++) if (dn[f] && di[f] < N) d[di[f]] = 0; e[fr] <= '{v: 1, i: 0, c: pc, dep: d, op: po}; age[fr] <= val; for (int i = 0; i < N; i++) if (i != fr) age[i][fr] <= 0; end
    for (int f = 0; f < F; f++) begin if (iv[f]) e[id[f]].i <= 1; cr[f] <= cr[f] - 4'(iv[f]) + 4'(dn[f] && cr[f] != 8); if (dn[f] && di[f] < N) begin e[di[f]].v <= 0; for (int i = 0; i < N; i++) if (val[i]) e[i].dep[di[f]] <= 0; end end end
endmodule
