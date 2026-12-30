// non-blocking buffer: 4 ways, tags with pseudo LRU, MSHR, victim data, parameterised structs passed as type parameters
package cc; localparam WAYS = 4, SETS = 32; typedef logic [21:0] tag_t; typedef struct packed { logic v, d; tag_t t; } te_t;
  typedef struct packed { logic v; logic [4:0] set; tag_t t; logic [1:0] way; logic [3:0] id; } ms_t;
  function automatic logic [1:0] victim(logic [2:0] p); return p[0] ? {1'b1, p[2]} : {1'b0, p[1]}; endfunction
  function automatic logic [2:0] touch(logic [2:0] p, logic [1:0] w); touch = p; touch[0] = ~w[1]; if (w[1]) touch[2] = ~w[0]; else touch[1] = ~w[0]; endfunction
endpackage
module f05 import cc::*; (input logic clk, rst_n, rq, input logic we, input logic [31:0] ad, input logic [3:0] id, output logic hit, miss, stall, output logic [1:0] way, output logic wb, output logic [31:0] wba, input logic fv, input logic [1:0] fi, output logic [3:0] fid, output logic [3:0] mv);
  te_t [WAYS-1:0] tg [SETS]; logic [2:0] lru [SETS]; ms_t ms [4]; logic [WAYS-1:0] h; logic [4:0] s; tag_t t; logic [1:0] vw, fr; logic same, any; te_t ve;
  assign s = ad[9:5], t = ad[31:10]; 
  always_comb begin h = '0; way = '0; for (int w = 0; w < WAYS; w++) begin h[w] = tg[s][w].v && tg[s][w].t == t; if (h[w]) way |= 2'(w); end
    vw = victim(lru[s]); for (int w = WAYS - 1; w >= 0; w--) if (!tg[s][w].v) vw = 2'(w); ve = tg[s][vw]; end
  always_comb begin same = 0; any = 0; fr = 0; for (int m = 3; m >= 0; m--) begin mv[m] = ms[m].v; if (ms[m].v && ms[m].set == s) same = 1; if (!ms[m].v) begin any = 1; fr = 2'(m); end end end
  assign hit = rq & |h, miss = rq & ~|h & ~same & any, stall = rq & ~|h & ~miss, wb = miss & ve.v & ve.d, wba = {ve.t, s, 5'd0}, fid = ms[fi].id;
  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) begin for (int i = 0; i < SETS; i++) begin lru[i] <= '0; for (int w = 0; w < WAYS; w++) begin tg[i][w].v <= 1'b0; tg[i][w].d <= 1'b0; end end foreach (ms[m]) ms[m] <= '0; end
    else begin
      if (hit) begin lru[s] <= touch(lru[s], way); if (we) tg[s][way].d <= 1'b1; end
      if (miss) begin tg[s][vw].v <= 1'b0; ms[fr] <= '{1'b1, s, t, vw, id}; end
      if (fv && ms[fi].v) begin ms[fi].v <= 1'b0; tg[ms[fi].set][ms[fi].way] <= '{v: 1'b1, d: 1'b0, t: ms[fi].t}; lru[ms[fi].set] <= touch(lru[ms[fi].set], ms[fi].way); end
    end
endmodule
