// KV cache tag + LRU matrix + MSHR, 4 way, 64 sets
module d06 (input logic clk, rst_n, input logic rv, input logic [31:0] ra, output logic hit, output logic [1:0] way, output logic miss, input logic fv, input logic [31:0] fa, output logic [3:0] mfull, input logic inv);
  typedef struct packed {logic v, d; logic [19:0] t;} tag_t; tag_t [3:0] tg [64]; logic [3:0][3:0] lru [64]; logic [3:0] h; typedef struct packed {logic v; logic [25:0] a; logic [2:0] n;} ms_t; ms_t ms [4]; logic [1:0] vic; wire [5:0] ix = ra[11:6]; logic [3:0] mh; logic [5:0] cnt; logic busy;
  always_comb begin for (int w = 0; w < 4; w++) h[w] = tg[ix][w].v && tg[ix][w].t == ra[31:12]; hit = rv && |h && !busy; way = {h[3] | h[2], h[3] | h[1]}; vic = 0; for (int w = 0; w < 4; w++) if (lru[fa[11:6]][w] == 0) vic = 2'(w); foreach (ms[i]) begin mh[i] = ms[i].v && ms[i].a == ra[31:6]; mfull[i] = ms[i].v; end miss = rv && !(|h) && !(|mh) && !(&mfull) && !busy; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin busy <= 1; cnt <= 0; for (int i = 0; i < 4; i++) ms[i] <= '0; end else if (busy) begin tg[cnt] <= '0; lru[cnt] <= '0; cnt <= cnt + 1; if (&cnt) busy <= 0; end else begin if (inv) busy <= 1;
    if (hit) for (int i = 0; i < 4; i++) begin lru[ix][way][i] <= i != way; if (i != way) lru[ix][i][way] <= 0; end
    if (miss) begin automatic logic dn = 0; for (int i = 0; i < 4; i++) if (!ms[i].v && !dn) begin ms[i] <= '{v: 1, a: ra[31:6], n: 0}; dn = 1; end end else foreach (mh[i]) if (rv && mh[i] && ms[i].n != '1) ms[i].n <= ms[i].n + 1;
    if (fv) begin tg[fa[11:6]][vic] <= '{v: 1, d: 0, t: fa[31:12]}; foreach (ms[i]) if (ms[i].v && ms[i].a == fa[31:6]) ms[i].v <= 0; end end
endmodule
