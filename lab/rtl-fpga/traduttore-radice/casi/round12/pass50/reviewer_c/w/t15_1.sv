`define SZ 1
// scoreboard/issue: N entries age matrix, wakeup by 4 tags, select 2 oldest per class, struct with ready bits, flush by mask
module t15 #(parameter int N = `ifdef SZ `SZ `else 8 `endif) (input logic clk, rst_n, input logic av, input logic [1:0][6:0] at, input logic [1:0] ar, input logic acl, output logic full, input logic [3:0] wv, input logic [3:0][6:0] wt, output logic [1:0] iv, output logic [1:0][$clog2(N)-1:0] ix, input logic fl, input logic [N-1:0] fm);
  typedef struct packed { logic v, cl; logic [1:0] r; logic [1:0][6:0] t; } e_t; e_t e [N]; logic [N-1:0][N-1:0] age; logic [N-1:0] fr, rq; logic [1:0][N-1:0] g;
  always_comb begin for (int i = 0; i < N; i++) begin fr[i] = !e[i].v; rq[i] = e[i].v && &e[i].r; end full = ~|fr; g = '0; iv = '0; ix = '0; for (int c = 0; c < 2; c++) for (int i = 0; i < N; i++) begin g[c][i] = rq[i] && e[i].cl == c[0]; for (int j = 0; j < N; j++) if (j != i && rq[j] && e[j].cl == c[0] && age[j][i]) g[c][i] = 0; if (g[c][i]) begin iv[c] = 1; ix[c] = i; end end end
  wire [N-1:0] al = fr & -fr;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin foreach (e[i]) e[i] <= '0; age <= '0; end else begin for (int i = 0; i < N; i++) begin
    for (int s = 0; s < 2; s++) for (int w = 0; w < 4; w++) if (wv[w] && wt[w] == e[i].t[s]) e[i].r[s] <= 1; if (g[0][i] || g[1][i] || (fl && fm[i])) e[i].v <= 0;
    if (av && al[i]) begin e[i] <= '{1'b1, acl, ar, at}; for (int j = 0; j < N; j++) begin age[i][j] <= 0; if (j != i) age[j][i] <= e[j].v; end end end end
endmodule
