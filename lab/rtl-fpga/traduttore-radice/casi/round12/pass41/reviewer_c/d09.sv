// HBM like controller: bank state array of structs, timers arrays, row hit scheduling, refresh, 3D arrays, multiple loops w. early exit flags; queue with holes
package mc; localparam BK = 4, QD = 6; typedef enum logic [1:0] {CLS, ACT, OPN, PRE} bs_e; typedef struct packed {bs_e s; logic [5:0] row; logic [3:0] t;} bank_t; typedef struct packed {logic v, w; logic [1:0] b; logic [5:0] r; logic [3:0] c; logic [2:0] id;} rq_t; typedef enum logic [2:0] {NO, AC, RD_, WR_, PR, RF} cmd_e; endpackage
module d09 import mc::*; (input logic clk, rst_n, input logic rv, input rq_t rq, output logic rr, output cmd_e cmd, output logic [1:0] cb, output logic [5:0] ca, output logic [2:0] cid, output logic rf);
  bank_t bk [BK]; rq_t q [QD]; logic [7:0] rfc; logic rfp; int hit, act, fr; logic allc;
  always_comb begin hit = -1; act = -1; fr = -1; allc = 1;
    for (int i = 0; i < QD; i++) begin if (q[i].v) begin if (bk[q[i].b].s == OPN && bk[q[i].b].t == 0 && bk[q[i].b].row == q[i].r) begin if (hit < 0) hit = i; end else if (act < 0 && bk[q[i].b].t == 0) act = i; end else fr = i; end
    foreach (bk[b]) if (bk[b].s != CLS || bk[b].t != 0) allc = 0; rr = fr >= 0 && !rfp;
    cmd = NO; cb = 0; ca = 0; cid = 0;
    if (rfp && allc) cmd = RF; else if (hit >= 0) begin cmd = q[hit].w ? WR_ : RD_; cb = q[hit].b; ca = {2'b0, q[hit].c}; cid = q[hit].id; end
    else if (rfp) begin for (int b = 0; b < BK; b++) if (bk[b].s == OPN && bk[b].t == 0) begin cmd = PR; cb = 2'(b); break; end end
    else if (act >= 0) begin cb = q[act].b; ca = q[act].r; cmd = bk[cb].s == CLS ? AC : PR; end end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin foreach (bk[b]) bk[b] <= '{s: CLS, default: '0}; foreach (q[i]) q[i] <= '0; rfc <= 0; rfp <= 0; rf <= 0; end else begin
    rfc <= rfc + 1; if (&rfc[4:0]) rfp <= 1; rf <= 0;
    foreach (bk[b]) if (bk[b].t != 0) bk[b].t <= bk[b].t - 1'b1; else if (bk[b].s == ACT) bk[b].s <= OPN; else if (bk[b].s == PRE) bk[b].s <= CLS;
    if (rv && rr) begin q[fr] <= rq; q[fr].v <= 1; end
    unique0 case (cmd) RF: begin rfp <= 0; rf <= 1; foreach (bk[b]) bk[b].t <= 4'd9; end AC: bk[cb] <= '{ACT, ca, 4'd3}; PR: begin bk[cb].s <= PRE; bk[cb].t <= 2; end RD_, WR_: begin q[hit].v <= 0; bk[cb].t <= cmd == WR_ ? 4 : 1; end endcase end
endmodule
