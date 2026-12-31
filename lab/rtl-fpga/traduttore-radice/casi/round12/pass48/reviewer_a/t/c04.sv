// dram scheduler: 16 bank machines, 32 entry queue, oldest ready with break, timers
module t #(Q=32, B=16)(input logic clk, rst_n, input logic v, w, input logic [3:0] bk, input logic [15:0] row, input logic [9:0] col, input logic [7:0] id, output logic rdy, output logic [2:0] cmd, output logic [3:0] cb, output logic [15:0] ca, output logic [7:0] cid);
  typedef enum logic [1:0] {IDLE, ACT, OPEN, PRE} st_t; typedef struct packed {logic v, w; logic [3:0] bk; logic [15:0] row; logic [9:0] col; logic [7:0] id; logic [5:0] age;} e_t;
  e_t q [Q]; st_t st [B]; logic [15:0] orow [B]; logic [3:0] tm [B]; logic [3:0] ccd; logic hit, nd; logic [4:0] sel, fr; logic hf;
  always_comb begin hf = 0; fr = 0; for (int i = 0; i < Q; i++) if (!q[i].v) begin fr = i[4:0]; hf = 1; break; end rdy = hf; end
  always_comb begin hit = 0; nd = 0; sel = 0; begin automatic logic [5:0] best = 0;
    for (int i = 0; i < Q; i++) if (q[i].v && st[q[i].bk] == OPEN && orow[q[i].bk] == q[i].row && ccd == 0 && (!hit || q[i].age > best)) begin hit = 1; sel = 5'(i); best = q[i].age; end
    if (!hit) for (int i = 0; i < Q; i++) begin if (!q[i].v) continue; if (tm[q[i].bk] != 0) continue; if (st[q[i].bk] == IDLE || st[q[i].bk] == OPEN && orow[q[i].bk] != q[i].row) begin nd = 1; sel = 5'(i); break; end end end end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin for (int i = 0; i < Q; i++) q[i] <= '0; for (int b = 0; b < B; b++) begin st[b] <= IDLE; orow[b] <= 0; tm[b] <= 0; end ccd <= 0; cmd <= 0; cb <= 0; ca <= 0; cid <= 0; end else begin
    cmd <= 0; if (ccd != 0) ccd <= ccd - 1;
    for (int b = 0; b < B; b++) begin if (tm[b] != 0) tm[b] <= tm[b] - 1; else case (st[b]) ACT: st[b] <= OPEN; PRE: st[b] <= IDLE; default: ; endcase end
    for (int i = 0; i < Q; i++) if (q[i].v && q[i].age != '1) q[i].age <= q[i].age + 1;
    if (hit) begin cmd <= q[sel].w ? 3'd4 : 3'd3; cb <= q[sel].bk; ca <= 16'(q[sel].col); cid <= q[sel].id; q[sel].v <= 0; ccd <= 4; end
    else if (nd) begin cb <= q[sel].bk; if (st[q[sel].bk] == IDLE) begin cmd <= 1; ca <= q[sel].row; st[q[sel].bk] <= ACT; orow[q[sel].bk] <= q[sel].row; tm[q[sel].bk] <= 6; end else begin cmd <= 2; st[q[sel].bk] <= PRE; tm[q[sel].bk] <= 5; end end
    if (v & hf) q[fr] <= '{v: 1, w: w, bk: bk, row: row, col: col, id: id, age: 0}; end
endmodule
