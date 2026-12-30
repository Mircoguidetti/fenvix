// HBM controller: 16 banks, FR-FCFS window of 16, tRCD/tRP/tRAS/tFAW/tCCD, refresh
package hbm; typedef enum logic [2:0] {C_NOP, C_ACT, C_RD, C_WR, C_PRE, C_REF} cmd_e;
  typedef struct packed { logic v, we, hit; logic [3:0] ba; logic [13:0] row; logic [5:0] col; logic [7:0] id; logic [5:0] age; } req_t;
  typedef struct packed { int unsigned rcd, rp, ras, faw, ccd, wtr, rfc, refi; } tim_t;
  localparam tim_t T = '{rcd: 14, rp: 14, ras: 33, faw: 16, ccd: 2, wtr: 8, rfc: 260, refi: 3900}; endpackage
module c09 import hbm::*; #(parameter W = 16) (input logic clk, rst_n, iv, output logic ir, input logic iwe, input logic [23:0] ia, input logic [7:0] iid, output cmd_e cmd, output logic [3:0] cba, output logic [13:0] crow, output logic [5:0] ccol, output logic [7:0] cid, output logic busy);
  req_t q [W]; logic [15:0] open; logic [13:0] row [16]; logic [5:0] t_act [16], t_pre [16]; logic [5:0] t_rcd [16]; logic [3:0][4:0] faw; logic [2:0] ccd; logic [3:0] wtr; logic [11:0] refi; logic [8:0] rfc; logic refp;
  logic [W-1:0] c_rw, c_act, c_pre, fr; logic [3:0] pick, slot; logic any_rw, any_act, any_pre, faw_ok; logic [5:0] best;
  always_comb begin faw_ok = 0; for (int i = 0; i < 4; i++) if (faw[i] == 0) faw_ok = 1; end
  always_comb for (int i = 0; i < W; i++) begin
    automatic req_t e = q[i]; fr[i] = !e.v;
    c_rw[i] = e.v && open[e.ba] && row[e.ba] == e.row && t_rcd[e.ba] == 0 && ccd == 0 && (e.we || wtr == 0) && !refp;
    c_act[i] = e.v && !open[e.ba] && t_pre[e.ba] == 0 && faw_ok && !refp && rfc == 0;
    c_pre[i] = e.v && open[e.ba] && row[e.ba] != e.row && t_act[e.ba] == 0;
    for (int j = 0; j < W; j++) if (q[j].v && q[j].ba == e.ba && q[j].row == row[e.ba] && open[e.ba]) c_pre[i] = 0;
  end
  assign any_rw = |c_rw, any_act = |c_act, any_pre = |c_pre, ir = |fr && rfc == 0;
  always_comb begin slot = 0; for (int i = W - 1; i >= 0; i--) if (fr[i]) slot = 4'(i); end
  always_comb begin automatic logic [W-1:0] c; c = any_rw ? c_rw : any_act ? c_act : c_pre; pick = 0; best = 0; for (int i = 0; i < W; i++) if (c[i] && q[i].age >= best) begin best = q[i].age; pick = 4'(i); end end
  logic allpre; always_comb begin allpre = open == 0; for (int b = 0; b < 16; b++) allpre &= t_pre[b] == 0; end
  always_comb begin cmd = C_NOP; cba = q[pick].ba; crow = q[pick].row; ccol = q[pick].col; cid = q[pick].id;
    if (refp) begin if (allpre) cmd = C_REF; else for (int b = 0; b < 16; b++) if (open[b] && t_act[b] == 0) begin cmd = C_PRE; cba = 4'(b); break; end end
    else if (any_rw) cmd = q[pick].we ? C_WR : C_RD; else if (any_act) cmd = C_ACT; else if (any_pre) cmd = C_PRE; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin q <= '{default: '0}; open <= 0; row <= '{default: '0}; t_act <= '{default: '0}; t_pre <= '{default: '0}; t_rcd <= '{default: '0}; faw <= 0; ccd <= 0; wtr <= 0; refi <= 12'(T.refi); rfc <= 0; refp <= 0; end
    else begin
      for (int i = 0; i < W; i++) if (q[i].v && !(&q[i].age)) q[i].age <= q[i].age + 1;
      if (iv && ir) q[slot] <= '{v: 1, we: iwe, hit: 0, ba: ia[9:6], row: ia[23:10], col: ia[5:0], id: iid, age: 0};
      for (int b = 0; b < 16; b++) begin if (t_act[b] != 0) t_act[b] <= t_act[b] - 1; if (t_pre[b] != 0) t_pre[b] <= t_pre[b] - 1; if (t_rcd[b] != 0) t_rcd[b] <= t_rcd[b] - 1; end
      for (int i = 0; i < 4; i++) if (faw[i] != 0) faw[i] <= faw[i] - 1;
      if (ccd != 0) ccd <= ccd - 1; if (wtr != 0) wtr <= wtr - 1; if (rfc != 0) rfc <= rfc - 1;
      if (refi == 0) begin refi <= 12'(T.refi); refp <= 1; end else refi <= refi - 1;
      case (cmd)
        C_ACT: begin open[cba] <= 1; row[cba] <= crow; t_act[cba] <= 6'(T.ras); t_rcd[cba] <= 6'(T.rcd); for (int i = 0; i < 4; i++) if (faw[i] == 0) begin faw[i] <= 5'(T.faw); break; end end
        C_RD, C_WR: begin q[pick].v <= 0; ccd <= 3'(T.ccd); if (cmd == C_WR) wtr <= 4'(T.wtr); end
        C_PRE: begin open[cba] <= 0; t_pre[cba] <= 6'(T.rp); end
        C_REF: begin refp <= 0; rfc <= 9'(T.rfc); end
        default: ;
      endcase
    end
  assign busy = refp | rfc != 0;
endmodule
