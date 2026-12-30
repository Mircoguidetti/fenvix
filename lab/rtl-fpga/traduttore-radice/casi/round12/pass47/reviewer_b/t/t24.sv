// table of 64 structs with 8 set ports and 8 clear ports, counters and matching, all in one process with = and then <=
module t24 #(parameter D = 64, P = 8) (input logic clk, rst, input logic [P-1:0] sv, cv, input logic [P-1:0][5:0] si, ci, input logic [P-1:0][15:0] sd, input logic [15:0] k, output logic [D-1:0] hit, output logic [6:0] used, output logic [P-1:0][15:0] old);
  typedef struct packed {logic v; logic [15:0] d; logic [3:0] c;} e_t; e_t t [D];
  always_ff @(posedge clk) begin e_t n [D]; logic [6:0] u; n = t; for (int p = 0; p < P; p++) begin old[p] <= n[si[p]].d; if (cv[p] && n[ci[p]].v) begin n[ci[p]].v = 0; n[ci[p]].c = n[ci[p]].c + 1; end if (sv[p]) begin n[si[p]].v = 1; n[si[p]].d = sd[p]; end end u = 0; for (int i = 0; i < D; i++) begin u += n[i].v; hit[i] <= n[i].v && n[i].d == k; end used <= u; if (rst) for (int i = 0; i < D; i++) n[i] = '0; t <= n; end
endmodule
