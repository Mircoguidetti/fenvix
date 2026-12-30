// 256 entry CAM/TLB with a tree LRU, free list bit vector, priority encoders by function
module s08 #(parameter E = 256) (input logic clk, rst_n, lk, fill, inv, input logic [35:0] va, input logic [27:0] pa, output logic hit, output logic [27:0] po, output logic [$clog2(E)-1:0] way);
  localparam L = $clog2(E); typedef struct packed { logic v; logic [1:0] sz; logic [35:0] t; logic [27:0] p; } e_t; e_t e [E]; logic [E-2:0] plru; logic [E-1:0] h; logic [L-1:0] vic, fr; logic anyf;
  function automatic logic [L-1:0] enc(input logic [E-1:0] x); enc = '0; for (int i = 0; i < E; i++) if (x[i]) enc |= L'(i); endfunction
  function automatic logic m(input e_t x, input logic [35:0] a); case (x.sz) 0: return x.v && x.t == a; 1: return x.v && x.t[35:9] == a[35:9]; default: return x.v && x.t[35:18] == a[35:18]; endcase endfunction
  always_comb begin for (int i = 0; i < E; i++) h[i] = m(e[i], va); hit = lk & |h; way = enc(h); po = '0; for (int i = 0; i < E; i++) po |= {28{h[i]}} & e[i].p;
    anyf = 0; fr = '0; for (int i = E - 1; i >= 0; i--) if (!e[i].v) begin fr = L'(i); anyf = 1; end
    vic = '0; begin automatic int n = 0; for (int l = 0; l < L; l++) begin vic = {vic[L-2:0], plru[n]}; n = 2 * n + 1 + int'(plru[n]); end end end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin plru <= '0; for (int i = 0; i < E; i++) e[i] <= '0; end else begin
    if (inv) for (int i = 0; i < E; i++) begin if (e[i].t[35:18] == va[35:18]) e[i].v <= 0; end else if (fill) e[anyf ? fr : vic] <= '{v: 1, sz: va[1:0], t: va, p: pa};
    if (hit) begin automatic int n = 0; for (int l = L - 1; l >= 0; l--) begin plru[n] <= ~way[l]; n = 2 * n + 1 + int'(way[l]); end end end
endmodule
