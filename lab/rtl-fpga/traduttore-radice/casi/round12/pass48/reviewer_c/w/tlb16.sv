// CAM / tag lookup with PLRU tree and MSHR; unique case inside, casez masks
module lane_t #(parameter W = 8, SETS = 16, T = 20) (input logic clk, rst_n, rq, input logic [31:0] a, input logic fill, input logic [2:0] fw, input logic [31:0] fa, input logic [1:0] fst, output logic hit, miss, output logic [2:0] way, vic, output logic [1:0] sto, output logic [3:0] mc);
  typedef enum logic [1:0] {MI, SH, EX, MO} mesi_e; typedef struct packed { mesi_e st; logic [T-1:0] tag; } tg_t;
  tg_t tg [SETS][W]; logic [W-2:0] pl [SETS]; logic [3:0] ix, fi; logic [W-1:0] h; mesi_e nst; logic [3:0] ms_v; logic [3:0][27:0] ms_a; logic mhit;
  assign ix = a[7:4], fi = fa[7:4];
  for (genvar w = 0; w < W; w++) assign h[w] = tg[ix][w].st != MI && tg[ix][w].tag == a[31-:T];
  function automatic logic [2:0] lru(input logic [6:0] p); lru[2] = p[0]; lru[1] = p[1 + 32'(p[0])]; lru[0] = p[3 + 32'({p[0], p[1 + 32'(p[0])]})]; endfunction
  function automatic logic [6:0] upd(input logic [6:0] p, input logic [2:0] w); upd = p; upd[0] = ~w[2]; upd[1 + 32'(w[2])] = ~w[1]; upd[3 + 32'(w[2:1])] = ~w[0]; endfunction
  always_comb begin way = '0; unique casez (h) 8'b???????1: way = 0; 8'b??????10: way = 1; 8'b?????100: way = 2; 8'b????1000: way = 3; 8'b???10000: way = 4; 8'b??100000: way = 5; 8'b?1000000: way = 6; 8'b10000000: way = 7; default: way = 0; endcase end
  assign hit = rq & |h, vic = lru(pl[ix]), sto = tg[ix][way].st; always_comb begin mhit = 0; for (int i = 0; i < 4; i++) mhit |= ms_v[i] && ms_a[i] == a[31:4]; mc = 4'($countones(ms_v)); end assign miss = rq & ~|h & ~mhit;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin for (int s = 0; s < SETS; s++) begin pl[s] <= '0; for (int w = 0; w < W; w++) tg[s][w].st <= MI; end ms_v <= '0; ms_a <= '0; end else begin
    if (hit) begin pl[ix] <= upd(pl[ix], way); if (tg[ix][way].st == EX) tg[ix][way].st <= MO; end
    if (fill) begin tg[fi][fw] <= '{st: mesi_e'(fst), tag: fa[31-:T]}; for (int i = 0; i < 4; i++) if (ms_v[i] && ms_a[i] == fa[31:4]) ms_v[i] <= 1'b0; end
    if (miss) begin for (int i = 0; i < 4; i++) if (!ms_v[i]) begin ms_v[i] <= 1'b1; ms_a[i] <= a[31:4]; break; end end end
endmodule

module t #(parameter N = 16) (input logic clk, input logic [N-1:0] rst_n, input logic [N-1:0] rq, input logic [N-1:0][31:0] a, input logic [N-1:0] fill, input logic [N-1:0][2:0] fw, input logic [N-1:0][31:0] fa, input logic [N-1:0][1:0] fst, output logic [N-1:0] hit, output logic [N-1:0] miss, output logic [N-1:0][2:0] way, output logic [N-1:0][2:0] vic, output logic [N-1:0][1:0] sto, output logic [N-1:0][3:0] mc);
  for (genvar i = 0; i < N; i++) begin : ln lane_t u (.clk, .rst_n(rst_n[i]), .rq(rq[i]), .a(a[i]), .fill(fill[i]), .fw(fw[i]), .fa(fa[i]), .fst(fst[i]), .hit(hit[i]), .miss(miss[i]), .way(way[i]), .vic(vic[i]), .sto(sto[i]), .mc(mc[i])); end
endmodule
