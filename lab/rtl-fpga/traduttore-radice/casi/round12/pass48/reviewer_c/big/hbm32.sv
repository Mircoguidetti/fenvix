package hbm_pkg;
  localparam int NB = 16, NQ = 32, RW = 14, CW = 6;
  typedef enum logic [2:0] {S_IDLE, S_ACT, S_OPEN, S_RD, S_WR, S_PRE, S_REF} st_e;
  typedef enum logic [2:0] {C_NOP, C_ACT, C_RD, C_WR, C_PRE, C_REF} cmd_e;
  typedef struct packed { logic v, we; logic [3:0] bank; logic [RW-1:0] row; logic [CW-1:0] col; logic [7:0] id; } req_t;
  typedef struct packed { logic [7:0] tRCD, tRP, tRAS, tCCD, tWTR, tRFC; logic [15:0] tREFI; } tim_t;
endpackage
module t import hbm_pkg::*; (input logic clk, rst_n, input req_t rq, output logic rdy, input tim_t T, output cmd_e cmd, output logic [3:0] ba, output logic [RW-1:0] ad, output logic [7:0] rid, output logic rv);
  st_e st [NB]; logic [RW-1:0] row [NB]; logic [7:0] tm [NB], ras [NB]; req_t q [NQ]; logic [NQ-1:0] older [NQ]; logic [NQ-1:0] val, hit, can, conf, sel; logic [15:0] rf; logic refp; logic [7:0] ccd, wtr; logic [4:0] fr, si;
  always_comb begin for (int i = 0; i < NQ; i++) val[i] = q[i].v; fr = '0; for (int i = NQ-1; i >= 0; i--) if (!val[i]) fr = 5'(i); end
  assign rdy = ~&val && !refp;
  always_comb begin
    for (int i = 0; i < NQ; i++) begin automatic logic [3:0] b = q[i].bank;
      hit[i] = val[i] && st[b] == S_OPEN && row[b] == q[i].row && tm[b] == 0 && ccd == 0 && (q[i].we || wtr == 0);
      can[i] = val[i] && st[b] == S_IDLE && tm[b] == 0 && !refp; conf[i] = val[i] && st[b] == S_OPEN && row[b] != q[i].row && ras[b] == 0; end
    for (int i = 0; i < NQ; i++) begin sel[i] = hit[i]; for (int j = 0; j < NQ; j++) if (hit[j] && older[i][j]) sel[i] = 1'b0; end
    if (sel == 0) for (int i = 0; i < NQ; i++) begin sel[i] = can[i] | conf[i]; for (int j = 0; j < NQ; j++) if ((can[j] | conf[j]) && older[i][j]) sel[i] = 1'b0;
      for (int j = 0; j < NQ; j++) if (val[j] && q[j].bank == q[i].bank && older[i][j]) sel[i] = 1'b0; end
    si = '0; for (int i = 0; i < NQ; i++) if (sel[i]) si |= 5'(i);
    cmd = C_NOP; ba = q[si].bank; ad = q[si].row;
    if (|sel) if (hit[si]) begin cmd = q[si].we ? C_WR : C_RD; ad = RW'(q[si].col); end else cmd = can[si] ? C_ACT : C_PRE;
  end
  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) begin for (int b = 0; b < NB; b++) begin st[b] <= S_IDLE; tm[b] <= '0; ras[b] <= '0; row[b] <= '0; end for (int i = 0; i < NQ; i++) begin q[i] <= '0; older[i] <= '0; end rf <= '0; refp <= 0; ccd <= 0; wtr <= 0; rv <= 0; rid <= 0; end
    else begin
      for (int b = 0; b < NB; b++) begin if (tm[b] != 0) tm[b] <= tm[b] - 1'b1; if (ras[b] != 0) ras[b] <= ras[b] - 1'b1; if (st[b] == S_ACT && tm[b] == 0) st[b] <= S_OPEN; if (st[b] inside {S_PRE, S_REF} && tm[b] == 0) st[b] <= S_IDLE; end
      if (ccd != 0) ccd <= ccd - 1'b1; if (wtr != 0) wtr <= wtr - 1'b1;
      if (rq.v && rdy) begin q[fr] <= rq; older[fr] <= val; for (int i = 0; i < NQ; i++) older[i][fr] <= 1'b0; end
      rv <= cmd == C_RD; rid <= q[si].id;
      unique case (cmd) C_ACT: begin st[ba] <= S_ACT; tm[ba] <= T.tRCD; ras[ba] <= T.tRAS; row[ba] <= ad; end
        C_RD, C_WR: begin q[si].v <= 1'b0; ccd <= T.tCCD; if (cmd == C_WR) wtr <= T.tWTR; for (int i = 0; i < NQ; i++) older[i][si] <= 1'b0; end
        C_PRE: begin st[ba] <= S_PRE; tm[ba] <= T.tRP; end default: ; endcase
      rf <= rf == T.tREFI ? '0 : rf + 1'b1; if (rf == T.tREFI) refp <= 1'b1;
      if (refp && val == 0) begin automatic logic ok = 1'b1; for (int b = 0; b < NB; b++) ok &= st[b] == S_IDLE; if (ok) begin for (int b = 0; b < NB; b++) begin st[b] <= S_REF; tm[b] <= T.tRFC; end refp <= 1'b0; end end
    end
endmodule
