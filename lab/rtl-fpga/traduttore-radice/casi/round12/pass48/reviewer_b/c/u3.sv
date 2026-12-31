// packed struct arrays across ports, struct member writes at dynamic index, function on struct arrays, wildcard ports
package q; localparam int E=4; typedef enum logic [2:0] {FREE=0, ALLOC=3, WAIT=5, DONE=6} s_t; typedef struct packed {s_t st; logic [3:0] id; logic [7:0] cnt;} mshr_t; typedef mshr_t [E-1:0] tab_t;
 function automatic logic [E-1:0] sel(input tab_t t, input s_t s); foreach (t[i]) sel[i] = t[i].st == s; endfunction endpackage
module core import q::*; (input logic clk, rst_n, input logic al, input logic [3:0] id, input logic rsp, input logic [1:0] rix, output tab_t tab, output logic [E-1:0] fr, dn, output logic full);
  tab_t nx; logic [1:0] fi; always_comb begin fi='0; for (int i=E-1;i>=0;i--) if (fr[i]) fi = i[1:0]; end
  assign fr = sel(tab, FREE), dn = sel(tab, DONE), full = ~|fr;
  always_comb begin nx = tab; for (int i=0;i<E;i++) begin priority case (tab[i].st) FREE: ; ALLOC: nx[i].st = WAIT; WAIT: nx[i].cnt = tab[i].cnt + 8'd1; DONE: if (tab[i].cnt[0]) nx[i] = '{st:FREE, default:'0}; else nx[i].cnt--; default: nx[i].st = FREE; endcase end
    if (al && !full) nx[fi] = '{st:ALLOC, id:id, cnt:'0}; if (rsp && tab[rix].st inside {ALLOC, WAIT}) begin nx[rix].st = DONE; nx[rix].cnt[7:4] = '0; end end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) tab <= {E{mshr_t'('0)}}; else tab <= nx;
endmodule
module t import q::*; (input logic clk, rst_n, al, input logic [3:0] id, input logic rsp, input logic [1:0] rix, output logic [59:0] o, output logic [3:0] fr, dn, output logic full); tab_t tab; core u(.*); assign o = tab; endmodule
