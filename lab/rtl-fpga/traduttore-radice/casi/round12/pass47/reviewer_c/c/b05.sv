// HBM controller piece: per bank FSM in a packed struct array, timers, age matrix scheduler 32 entries
package hb; typedef enum logic [1:0] {CL, OP, AC, PR} bs_e; typedef struct packed {bs_e s; logic [13:0] row; logic [4:0] t;} bank_t; typedef struct packed {logic v, wr; logic [3:0] ba; logic [13:0] row; logic [5:0] col;} req_t; endpackage
module b05 import hb::*; #(parameter int Q = 32) (input logic clk, rst, input req_t rq, output logic rdy, output logic [2:0] cmd, output logic [3:0] ba, output logic [13:0] ad, output logic [Q-1:0] occ, input logic refresh);
  bank_t [15:0] bk; req_t e [Q]; logic [Q-1:0][Q-1:0] age; logic [Q-1:0] hit, act, pre, sel, val; logic [$clog2(Q)-1:0] fr, si; logic [4:0] faw [4]; 
  always_comb begin foreach (val[i]) val[i] = e[i].v; rdy = !(&val); fr = '0; for (int i = Q-1; i >= 0; i--) if (!val[i]) fr = i; end
  always_comb for (int i = 0; i < Q; i++) begin automatic bank_t b = bk[e[i].ba]; hit[i] = val[i] && b.s == OP && b.row == e[i].row && b.t == 0; act[i] = val[i] && b.s == CL && b.t == 0 && faw[3] == 0; pre[i] = val[i] && b.s == OP && b.row != e[i].row && b.t == 0; end
  always_comb begin logic [Q-1:0] c; c = |hit ? hit : |act ? act : pre; for (int i = 0; i < Q; i++) sel[i] = c[i] && !(|(c & age[i])); si = '0; for (int i = 0; i < Q; i++) if (sel[i]) si |= i[$clog2(Q)-1:0]; cmd = refresh ? 3'd7 : |hit ? {1'b0, 1'b1, e[si].wr} : |act ? 3'd4 : |pre ? 3'd5 : 3'd0; ba = e[si].ba; ad = cmd == 4 ? e[si].row : {8'b0, e[si].col}; end
  always_ff @(posedge clk) if (rst) begin for (int i = 0; i < Q; i++) begin e[i].v <= 0; end age <= '0; bk <= '0; faw <= '{default: 0}; end else begin
    for (int b = 0; b < 16; b++) if (bk[b].t != 0) bk[b].t <= bk[b].t - 1; else if (bk[b].s == AC) bk[b].s <= OP; else if (bk[b].s == PR) bk[b].s <= CL;
    foreach (faw[i]) if (faw[i] != 0) faw[i] <= faw[i] - 1;
    if (rdy && rq.v) begin e[fr] <= rq; age[fr] <= val; for (int i = 0; i < Q; i++) age[i][fr] <= 0; end
    unique case (cmd) 3'd2, 3'd3: begin e[si].v <= 0; bk[ba].t <= 5'd4; for (int i = 0; i < Q; i++) age[i][si] <= 0; end
      3'd4: begin bk[ba] <= '{s: AC, row: e[si].row, t: 5'd12}; faw[0] <= 20; for (int i = 1; i < 4; i++) faw[i] <= faw[i-1]; end
      3'd5: begin bk[ba].s <= PR; bk[ba].t <= 5'd10; end
      3'd7: for (int b = 0; b < 16; b++) bk[b] <= '{s: CL, row: '0, t: 5'd31}; default: ; endcase end
  assign occ = val;
endmodule
