//C b05 clk=2
// command scheduler of a memory controller: queue with age matrix, bank machines with timers in arrays of structs
package hbm_pkg; typedef enum logic [2:0] {B_IDLE, B_ACT, B_OPEN, B_PRE, B_REF} bs_e; typedef struct packed {bs_e s; logic [13:0] row; logic [4:0] t; } bank_t;
 typedef struct packed { logic v, wr; logic [1:0] bg; logic [1:0] ba; logic [13:0] row; logic [5:0] col; logic [5:0] id; } req_t; endpackage
module b05 import hbm_pkg::*; #(parameter int Q = 32)(input logic clk, rst_n, input req_t in, output logic rdy, output logic cv, output logic [2:0] cmd, output logic [3:0] cb, output logic [13:0] ca, output logic [5:0] cid, input logic refr);
  req_t q [Q]; logic [Q-1:0] age [Q]; bank_t [15:0] bk; logic [Q-1:0] hit, act, pre, el, win; logic [$clog2(Q)-1:0] fr, wi; logic any, fv; logic [2:0] tccd; logic lw; logic [3:0] tfaw [4]; logic [1:0] fp;
  always_comb begin
    fv = 0; fr = '0; for (int i = Q-1; i >= 0; i--) if (!q[i].v) begin fv = 1; fr = i; end
    rdy = fv;
    for (int i = 0; i < Q; i++) begin
      automatic bank_t b = bk[{q[i].bg, q[i].ba}];
      hit[i] = q[i].v && b.s == B_OPEN && b.t == 0 && b.row == q[i].row && tccd == 0;
      pre[i] = q[i].v && b.s == B_OPEN && b.t == 0 && b.row != q[i].row;
      act[i] = q[i].v && b.s == B_IDLE && b.t == 0 && tfaw[fp] == 0 && !refr;
    end
    el = |hit ? hit : |act ? act : pre;
    for (int i = 0; i < Q; i++) win[i] = el[i] & ~|(el & age[i]);
    any = |win; wi = '0; for (int i = 0; i < Q; i++) if (win[i]) wi |= $clog2(Q)'(i);
    cv = any; cb = {q[wi].bg, q[wi].ba}; cid = q[wi].id; cmd = {|hit, |act & ~|hit, q[wi].wr}; ca = |hit ? 14'(q[wi].col) : q[wi].row;
  end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin for (int i = 0; i < Q; i++) begin q[i] <= '0; age[i] <= '0; end end else begin
    if (any & |hit) begin q[wi].v <= 0; for (int i = 0; i < Q; i++) age[i][wi] <= 0; end
    if (in.v & rdy) begin q[fr] <= in; for (int i = 0; i < Q; i++) begin age[fr][i] <= q[i].v & ~(any & |hit & wi == i); end end
  end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin bk <= '0; tccd <= '0; fp <= '0; lw <= 0; foreach (tfaw[i]) tfaw[i] <= '0; end else begin
    foreach (tfaw[i]) if (tfaw[i] != 0) tfaw[i] <= tfaw[i] - 1;
    if (tccd != 0) tccd <= tccd - 1;
    for (int b = 0; b < 16; b++) begin
      if (bk[b].t != 0) bk[b].t <= bk[b].t - 1;
      case (bk[b].s) B_ACT: if (bk[b].t == 0) bk[b].s <= B_OPEN; B_PRE, B_REF: if (bk[b].t == 0) bk[b].s <= B_IDLE; B_IDLE: if (refr & bk[b].t == 0) begin bk[b].s <= B_REF; bk[b].t <= 5'd20; end default: ; endcase
    end
    if (any) begin
      if (|hit) begin tccd <= lw != q[wi].wr ? 5 : 2; lw <= q[wi].wr; bk[cb].t <= q[wi].wr ? 9 : 4; end
      else if (|act) begin bk[cb] <= '{s: B_ACT, row: q[wi].row, t: 5'd7}; tfaw[fp] <= 4'd15; fp <= fp + 1; end
      else begin bk[cb].s <= B_PRE; bk[cb].t <= 5'd7; end
    end
  end
endmodule
