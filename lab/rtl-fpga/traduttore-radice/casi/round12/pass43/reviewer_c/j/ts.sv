// transaction scheduler / dram controller style: table of banks with timers, unpacked struct (non packed) avoided, queue with ages, enum fsm per bank in functions, 'break', nested struct arrays, priority with casez on enum
package dp; localparam int NB = 8, NQ = 8, RW = 14, CW = 10;
 typedef enum logic [2:0] {S_IDLE, S_ACT, S_OPEN, S_PRE, S_REF} bs_e;
 typedef struct packed { bs_e st; logic [RW-1:0] row; logic [4:0] tmr; logic [3:0] wtr; } bank_t;
 typedef struct packed { logic v, we; logic [2:0] bk; logic [RW-1:0] row; logic [CW-1:0] col; logic [5:0] id; logic [7:0] age; } q_t;
 typedef enum logic [1:0] {C_NOP, C_ACT, C_RDWR, C_PRE} cmd_e;
 typedef struct packed { cmd_e c; logic we; logic [2:0] bk; logic [RW-1:0] a; logic [5:0] id; } cmd_t;
endpackage
module ts import dp::*; (input logic clk, rst_n, input logic rv, output logic rr, input logic rwe, input logic [26:0] ra, input logic [5:0] rid, input logic refr, output cmd_t cmd, output logic [NB-1:0] open_o, output logic [3:0] occ);
 bank_t bk [NB], bn [NB]; q_t q [NQ], qn [NQ]; cmd_t cn; logic [7:0] rfc; logic rfp;
 function automatic logic [4:0] tm(bs_e s); case (s) S_ACT: return 5; S_OPEN: return 9; S_PRE: return 4; S_REF: return 20; default: return 0; endcase endfunction
 always_comb begin
  automatic int best = -1; automatic logic [8:0] bage = '0; bn = bk; qn = q; cn = '{c: C_NOP, default: '0}; rr = 1'b0; occ = '0;
  foreach (bn[b]) begin if (bk[b].tmr != 0) bn[b].tmr = bk[b].tmr - 1'b1; if (bk[b].wtr != 0) bn[b].wtr--; 
   if (bk[b].tmr == 1) unique case (bk[b].st) S_ACT: bn[b].st = S_OPEN; S_PRE, S_REF: bn[b].st = S_IDLE; default: ; endcase end
  for (int i = 0; i < NQ; i++) if (q[i].v) begin occ++; if (q[i].age != '1) qn[i].age++; 
   if (bk[q[i].bk].st == S_OPEN && bk[q[i].bk].row == q[i].row && (q[i].we || bk[q[i].bk].wtr == 0) && {1'b1, q[i].age} > bage) begin best = i; bage = {1'b1, q[i].age}; end
   else if (bk[q[i].bk].st == S_IDLE && !rfp && {1'b0, q[i].age} >= bage && !bage[8]) begin best = i; bage = {1'b0, q[i].age}; end
   else if (bk[q[i].bk].st == S_OPEN && bk[q[i].bk].row != q[i].row && bk[q[i].bk].tmr == 0 && best < 0) best = i; end
  if (best >= 0) begin automatic q_t s = q[best]; cn.bk = s.bk; cn.id = s.id; cn.we = s.we;
   if (bk[s.bk].st == S_IDLE) begin cn.c = C_ACT; cn.a = s.row; bn[s.bk] = '{st: S_ACT, row: s.row, tmr: tm(S_ACT), wtr: '0}; end
   else if (bk[s.bk].row == s.row) begin cn.c = C_RDWR; cn.a = RW'(s.col); qn[best].v = 1'b0; bn[s.bk].tmr = tm(S_OPEN); if (s.we) for (int b = 0; b < NB; b++) bn[b].wtr = 4'd6; end
   else begin cn.c = C_PRE; bn[s.bk].st = S_PRE; bn[s.bk].tmr = tm(S_PRE); end end
  else if (rfp) begin automatic logic all = 1; foreach (bk[b]) all &= bk[b].st == S_IDLE; if (all) foreach (bn[b]) begin bn[b].st = S_REF; bn[b].tmr = tm(S_REF); end end
  for (int i = 0; i < NQ; i++) if (!q[i].v) begin rr = 1'b1; if (rv) qn[i] = '{v: 1'b1, we: rwe, bk: ra[12:10], row: ra[26:13], col: ra[9:0], id: rid, age: '0}; break; end
 end
 always_comb foreach (open_o[b]) open_o[b] = bk[b].st inside {S_OPEN, S_ACT};
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin foreach (bk[b]) bk[b] <= '{st: S_IDLE, default: '0}; foreach (q[i]) q[i] <= '0; cmd <= '0; rfc <= '0; rfp <= '0; end
  else begin bk <= bn; q <= qn; cmd <= cn; rfc <= rfc + 1; if (refr || &rfc) rfp <= 1'b1; else if (bk[0].st == S_REF) rfp <= 1'b0; end
endmodule
