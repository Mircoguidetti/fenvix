// linked list buffer manager: next pointers in struct, head/tail per queue, free list, functions with ref to arrays, wide payload
package ll; parameter int N = 32, Q = 8; typedef logic [4:0] p_t; typedef struct packed {p_t nxt; logic last; logic [90:0] d;} n_t; endpackage
module e04 import ll::*; (input logic clk, rst, enq, input logic [2:0] eq, input logic [90:0] ed, input logic deq, input logic [2:0] dq, output logic ok, dv, output logic [90:0] dd, output logic [5:0] fcnt);
  n_t m [N]; p_t hd [Q], tl [Q]; logic [5:0] len [Q]; p_t fh; logic [5:0] init; wire rdy = init[5];
  assign ok = rdy && fcnt > 1; assign dv = rdy && len[dq] != 0; assign dd = m[hd[dq]].d;
  always_ff @(posedge clk) if (rst) begin init <= 0; fh <= 0; fcnt <= N; len <= '{default: '0}; end
    else if (!rdy) begin m[init[4:0]].nxt <= init[4:0] + 1; init <= init + 1; end
    else begin automatic logic e = enq && ok, d = deq && dv;
      if (e) begin m[fh].d <= ed; m[fh].last <= 1; if (len[eq] != 0 && !(d && dq == eq && len[eq] == 1)) begin m[tl[eq]].nxt <= fh; m[tl[eq]].last <= 0; end else hd[eq] <= fh; tl[eq] <= fh; fh <= m[fh].nxt; end
      if (d) begin if (len[dq] > 1) hd[dq] <= m[hd[dq]].nxt; m[hd[dq]].nxt <= e ? m[fh].nxt : fh; fh <= hd[dq]; end
      if (e && d) begin if (eq != dq) begin len[eq] <= len[eq] + 1; len[dq] <= len[dq] - 1; end end else if (e) begin len[eq] <= len[eq] + 1; fcnt <= fcnt - 1; end else if (d) begin len[dq] <= len[dq] - 1; fcnt <= fcnt + 1; end end
endmodule
