// crossbar with virtual channels, credits, round robin per output, functions with array arguments through packed types
package xp; localparam int P = 4, V = 2; typedef struct packed {logic [1:0] dst; logic vc; logic tail; logic [11:0] d;} flit_t; endpackage
module e05 import xp::*; (input logic clk, rst_n, input flit_t [P-1:0] fi, input logic [P-1:0] vi, output logic [P-1:0][V-1:0] cr_o, output flit_t [P-1:0] fo, output logic [P-1:0] vo, input logic [P-1:0][V-1:0] cr_i);
  flit_t buf_ [P][V][4]; logic [1:0] rp [P][V], wp [P][V]; logic [2:0] cn [P][V]; logic [2:0] cred [P][V]; logic [2:0] rr [P]; logic [P-1:0][V-1:0][P-1:0] lock; logic [P-1:0][V-1:0] pop;
  logic [P-1:0][P*V-1:0] rq, gn;
  always_comb begin rq = '0; for (int i = 0; i < P; i++) for (int v = 0; v < V; v++) if (cn[i][v] != 0) begin flit_t h; h = buf_[i][v][rp[i][v]]; if (cred[h.dst][v] != 0 && (lock[h.dst][v] == 0 || lock[h.dst][v][i])) rq[h.dst][i*V+v] = 1; end end
  always_comb begin gn = '0; pop = '0; fo = '0; vo = '0;
    for (int o = 0; o < P; o++) begin for (int k = 0; k < P*V; k++) begin automatic int n = (int'(rr[o]) + k) % (P*V); if (rq[o][n] && !pop[n/V]) begin gn[o][n] = 1; pop[n/V][n%V] = 1; fo[o] = buf_[n/V][n%V][rp[n/V][n%V]]; vo[o] = 1; break; end end end end
  assign cr_o = pop;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin rp <= '{default: '0}; wp <= '{default: '0}; cn <= '{default: '0}; cred <= '{default: 3'd4}; rr <= '{default: '0}; lock <= '0; end else begin
    for (int i = 0; i < P; i++) begin if (vi[i]) begin buf_[i][fi[i].vc][wp[i][fi[i].vc]] <= fi[i]; wp[i][fi[i].vc] <= wp[i][fi[i].vc] + 1; end for (int v = 0; v < V; v++) begin cn[i][v] <= cn[i][v] + (vi[i] && fi[i].vc == v) - pop[i][v]; if (pop[i][v]) rp[i][v] <= rp[i][v] + 1; end end
    for (int o = 0; o < P; o++) begin for (int v = 0; v < V; v++) cred[o][v] <= cred[o][v] + cr_i[o][v] - (vo[o] && fo[o].vc == v); if (vo[o]) begin for (int n = 0; n < P*V; n++) if (gn[o][n]) begin rr[o] <= 3'(n + 1); lock[o][n%V] <= fo[o].tail ? '0 : (P'(1) << (n/V)); end end end end
endmodule
