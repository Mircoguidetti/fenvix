module t(input clk, rst_n, input [8:0] iv, input [8:0][1:0] ivc, input [8:0][66:0] id, input [8:0][3:0] cr, output logic [8:0] ov, output logic [8:0][1:0] ovc, output logic [8:0][66:0] od, output logic [8:0][3:0] icr);
localparam P = 9, V = 4, D = 4; typedef struct packed {logic [2:0] dst; logic [63:0] pay;} f_t;
f_t [P-1:0][V-1:0][D-1:0] buf_; logic [P-1:0][V-1:0][1:0] rp; logic [P-1:0][V-1:0][1:0] wp; logic [P-1:0][V-1:0][2:0] cnt; logic [P-1:0][V-1:0][2:0] cred; logic [P-1:0][1:0] vptr; logic [P-1:0][2:0] pptr;
logic [P-1:0] sv; logic [P-1:0][1:0] svc; logic [P-1:0][2:0] sd; logic [P-1:0] gnt; logic [P-1:0][P-1:0] pg;
always_comb begin
 for (int p = 0; p < P; p++) begin sv[p] = 0; svc[p] = 0; sd[p] = 0; gnt[p] = 0; for (int o = 0; o < P; o++) pg[o][p] = 0; end
 for (int p = 0; p < P; p++) for (int j = 0; j < V; j++) begin automatic logic [1:0] c = vptr[p] + 2'(j); if (cnt[p][c] != 0 && cred[buf_[p][c][rp[p][c]].dst % P][c] != 0) begin sv[p] = 1; svc[p] = c; sd[p] = buf_[p][c][rp[p][c]].dst % P; break; end end
 for (int o = 0; o < P; o++) for (int j = 0; j < P; j++) begin automatic int i = (pptr[o] + j) % P; if (sv[i] && sd[i] == o) begin pg[o][i] = 1; gnt[i] = 1; break; end end end
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin ov <= 0; icr <= 0; ovc <= 0; od <= 0; for (int p = 0; p < P; p++) begin vptr[p] <= 0; pptr[p] <= 0; for (int c = 0; c < V; c++) begin rp[p][c] <= 0; wp[p][c] <= 0; cnt[p][c] <= 0; cred[p][c] <= 4; end end end
 else begin ov <= 0; icr <= 0;
  for (int p = 0; p < P; p++) begin if (iv[p]) begin buf_[p][ivc[p]][wp[p][ivc[p]]] <= id[p]; wp[p][ivc[p]] <= wp[p][ivc[p]] + 1; end
   for (int c = 0; c < V; c++) begin cnt[p][c] <= cnt[p][c] + 3'(iv[p] && ivc[p] == c) - 3'(gnt[p] && svc[p] == c); end
   if (gnt[p]) begin rp[p][svc[p]] <= rp[p][svc[p]] + 1; vptr[p] <= svc[p] + 1; icr[p][svc[p]] <= 1; end end
  for (int o = 0; o < P; o++) begin for (int i = 0; i < P; i++) if (pg[o][i]) begin ov[o] <= 1; ovc[o] <= svc[i]; od[o] <= buf_[i][svc[i]][rp[i][svc[i]]]; pptr[o] <= (i + 1) % P; end
   for (int c = 0; c < V; c++) begin automatic logic u = 0; for (int i = 0; i < P; i++) if (pg[o][i] && svc[i] == c) u = 1; cred[o][c] <= cred[o][c] + 3'(cr[o][c]) - 3'(u); end end end
endmodule
