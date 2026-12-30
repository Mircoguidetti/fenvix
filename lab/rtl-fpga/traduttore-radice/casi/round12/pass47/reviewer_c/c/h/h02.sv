// reorder buffer 128 entries, 8 wide alloc/complete/retire, struct arrays
package rb; typedef struct packed {logic v, d, ex; logic [5:0] pd, od; logic [4:0] rd; logic [39:0] pc;} r_t; endpackage
module h02 import rb::*; #(parameter int N = 128, W = 8) (input logic clk, rst_n, input logic [W-1:0] av, input logic [W-1:0][39:0] apc, input logic [W-1:0][4:0] ard, input logic [W-1:0][5:0] apd, aod, output logic [6:0] tail_o, output logic full, input logic [W-1:0] cv, cex, input logic [W-1:0][6:0] cid, output logic [W-1:0] rv, output logic [W-1:0][5:0] rod, output logic flush, output logic [39:0] epc);
  r_t e [N]; logic [6:0] h, t; logic [7:0] c; logic [3:0] na, nr;
  always_comb begin na = '0; for (int i = 0; i < W; i++) na += 4'(av[i]); full = c > 8'(N - W); rv = '0; nr = '0; flush = 0; epc = '0; rod = '0;
    for (int i = 0; i < W; i++) begin automatic r_t x = e[7'(h + i)]; if (!(x.v && x.d)) break; if (x.ex) begin if (i == 0) begin flush = 1; epc = x.pc; end break; end rv[i] = 1; rod[i] = x.od; nr++; end end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin h <= '0; t <= '0; c <= '0; foreach (e[i]) e[i] <= '0; end else if (flush) begin h <= '0; t <= '0; c <= '0; for (int i = 0; i < N; i++) e[i].v <= 0; end else begin
     if (!full) begin automatic logic [6:0] k = t; for (int i = 0; i < W; i++) if (av[i]) begin e[k] <= '{v: 1, d: 0, ex: 0, pd: apd[i], od: aod[i], rd: ard[i], pc: apc[i]}; k++; end t <= k; end
     for (int i = 0; i < W; i++) if (cv[i]) begin e[cid[i]].d <= 1; e[cid[i]].ex <= cex[i]; end
     for (int i = 0; i < W; i++) if (rv[i]) e[7'(h + i)].v <= 0; h <= h + 7'(nr); c <= c + (full ? 8'd0 : 8'(na)) - 8'(nr); end
  assign tail_o = t;
endmodule
