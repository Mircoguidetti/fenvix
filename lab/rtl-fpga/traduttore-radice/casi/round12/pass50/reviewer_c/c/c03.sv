// HBM controller front: per pseudo channel queues, timing counters in arrays of structs, activate window (tFAW) with shift register, refresh by bank, page policy, write drain hysteresis
package hb_pkg; typedef enum logic [2:0] {C_NOP, C_ACT, C_RD, C_WR, C_PRE, C_REF} cmd_e; typedef struct packed { logic v, we; logic [3:0] ba; logic [13:0] row; logic [4:0] col; logic [5:0] id; logic [5:0] age; } rq_t;
  typedef struct packed { logic open; logic [13:0] row; logic [4:0] tras, trp, trcd, trfc; } bk_t; localparam int Q = 8, B = 16; endpackage
module c03 import hb_pkg::*; (input logic clk, rst_n, input logic v, we, input logic [22:0] a, input logic [5:0] id, output logic r, output cmd_e cmd, output logic [3:0] cba, output logic [13:0] crow, output logic [4:0] ccol, output logic [5:0] cid, output logic [B-1:0] opn);
  rq_t q [Q]; bk_t bk [B]; logic [15:0] faw; logic [2:0] tccd, trrd; logic [4:0] twtr, trtw; logic drain; logic [11:0] tref; logic [3:0] rbk; logic rpend; logic [3:0] nw;
  logic [Q-1:0] hit, act, pre; logic [2:0] fr, wh, wa, wp; logic full; logic hh, ha, hp;
  always_comb begin
    full = 1; fr = 0; for (int i = Q - 1; i >= 0; i--) if (!q[i].v) begin full = 0; fr = 3'(i); end
    nw = 0; for (int i = 0; i < Q; i++) nw += 4'(q[i].v & q[i].we);
    for (int i = 0; i < Q; i++) begin
      automatic bk_t b = bk[q[i].ba];
      hit[i] = q[i].v && b.open && b.row == q[i].row && b.trcd == 0 && tccd == 0 && (q[i].we ? (trtw == 0 && drain) : (twtr == 0 && !drain));
      act[i] = q[i].v && !b.open && b.trp == 0 && b.trfc == 0 && trrd == 0 && $countones(faw) < 4 && !(rpend && rbk == q[i].ba);
      pre[i] = q[i].v && b.open && b.row != q[i].row && b.tras == 0;
      for (int j = 0; j < Q; j++) if (q[j].v && q[j].ba == q[i].ba && b.open && q[j].row == b.row) pre[i] = 0;
    end
    {hh, wh} = old(hit); {ha, wa} = old(act); {hp, wp} = old(pre);
  end
  function automatic logic [3:0] old(input logic [Q-1:0] m); logic [5:0] best; old = 0; best = 0; for (int i = 0; i < Q; i++) if (m[i] && (!old[3] || q[i].age > best)) begin old = {1'b1, 3'(i)}; best = q[i].age; end endfunction
  assign r = !full; always_comb foreach (opn[i]) opn[i] = bk[i].open;
  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) begin foreach (q[i]) q[i] <= '0; foreach (bk[i]) bk[i] <= '0; faw <= 0; tccd <= 0; trrd <= 0; twtr <= 0; trtw <= 0; drain <= 0; tref <= 0; rbk <= 0; rpend <= 0; cmd <= C_NOP; cba <= 0; crow <= 0; ccol <= 0; cid <= 0; end
    else begin
      cmd <= C_NOP; faw <= faw << 1; if (tccd != 0) tccd <= tccd - 1; if (trrd != 0) trrd <= trrd - 1; if (twtr != 0) twtr <= twtr - 1; if (trtw != 0) trtw <= trtw - 1;
      foreach (bk[i]) begin if (bk[i].tras != 0) bk[i].tras <= bk[i].tras - 1; if (bk[i].trp != 0) bk[i].trp <= bk[i].trp - 1; if (bk[i].trcd != 0) bk[i].trcd <= bk[i].trcd - 1; if (bk[i].trfc != 0) bk[i].trfc <= bk[i].trfc - 1; end
      foreach (q[i]) if (q[i].v && !(&q[i].age)) q[i].age <= q[i].age + 1;
      if (v && r) q[fr] <= '{v: 1, we: we, ba: a[8:5], row: a[22:9], col: a[4:0], id: id, age: 0};
      if (nw >= 5) drain <= 1; else if (nw <= 1) drain <= 0;
      tref <= tref + 1; if (tref == 97) begin tref <= 0; rpend <= 1; end
      if (rpend && bk[rbk].open && bk[rbk].tras == 0) begin cmd <= C_PRE; cba <= rbk; bk[rbk].open <= 0; bk[rbk].trp <= 7; end
      else if (rpend && !bk[rbk].open && bk[rbk].trp == 0) begin cmd <= C_REF; cba <= rbk; bk[rbk].trfc <= 20; rpend <= 0; rbk <= rbk + 1; end
      else if (hh) begin cmd <= q[wh].we ? C_WR : C_RD; cba <= q[wh].ba; ccol <= q[wh].col; cid <= q[wh].id; q[wh].v <= 0; tccd <= 1; if (q[wh].we) twtr <= 9; else trtw <= 5; end
      else if (ha) begin cmd <= C_ACT; cba <= q[wa].ba; crow <= q[wa].row; bk[q[wa].ba].open <= 1; bk[q[wa].ba].row <= q[wa].row; bk[q[wa].ba].trcd <= 6; bk[q[wa].ba].tras <= 15; trrd <= 2; faw[0] <= 1; end
      else if (hp) begin cmd <= C_PRE; cba <= q[wp].ba; bk[q[wp].ba].open <= 0; bk[q[wp].ba].trp <= 7; end
    end
endmodule
