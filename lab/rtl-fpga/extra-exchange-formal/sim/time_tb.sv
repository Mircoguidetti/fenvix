// The harnesses send_time.sv and recv_time.sv ("it does not get stuck") with choices at random instead of all the choices: many more messages and moments than
// the solver manages. One model is one run from the reset (time_main.cpp).
// `last` says how much margin the limits of the harnesses have.
`ifdef SEND
module send_tb (input logic clk, output logic hard, output int unsigned last);
  function automatic int unsigned up_to(input int unsigned n); up_to = $urandom_range(n); endfunction
  logic rst = 1, aw_wait = 0, w_wait = 0, b_wait = 0, rd_wait = 0; logic [1:0] n_lots, cr_who; logic [2:0] lot_who; logic [2:0][1:0] lot_n; logic [1:0][3:0] cr_at;
  int unsigned slow;                                   // how often the others make us wait: 0 never, 4 whenever they may
  initial begin
    slow = up_to(4); n_lots = 2'(1 + up_to(2)); cr_who = 2'(up_to(3)); lot_who = 3'(up_to(7)); cr_at = 8'(up_to(255));
    for (int i = 0; i < 3; i++) lot_n[i] = 2'(1 + up_to(2));
  end
  always_ff @(posedge clk) begin rst <= 0; aw_wait <= up_to(3) < slow; w_wait <= up_to(3) < slow; b_wait <= up_to(3) < slow; rd_wait <= up_to(3) < slow; end
  send_time h (.*);
  // hard: the largest case, and the ring was full on the way; last: cycles after which nothing was missing any more
  int unsigned c = 0; initial begin hard = 0; last = 0; end
  always_ff @(posedge clk) begin c <= c + 1; if (rst || !h.all) last <= c + 1; hard <= !rst && (hard || (h.all && h.full && h.lines_in == 4'd9)); end
endmodule
`else
module recv_tb (input logic clk, output logic hard, output int unsigned last);
  function automatic int unsigned up_to(input int unsigned n); up_to = $urandom_range(n); endfunction
  logic rst = 1, ar_wait = 0, r_wait = 0, o_wait = 0; logic [1:0][1:0] msgs_i, lines_i; logic [1:0][5:0][4:0] seen_at; logic [1:0][4:0] bell_at;
  int unsigned slow, late;                             // late: the last moment at which something becomes visible in this run
  initial begin
    slow = up_to(4); late = up_to(`TV);
    for (int i = 0; i < 2; i++) begin msgs_i[i] = 2'(up_to(2)); lines_i[i] = 2'(up_to(2)); bell_at[i] = 5'(up_to(late)); for (int l = 0; l < 6; l++) seen_at[i][l] = 5'(up_to(late)); end
  end
  always_ff @(posedge clk) begin rst <= 0; ar_wait <= !ar_wait && up_to(3) < slow; r_wait <= up_to(3) < slow; o_wait <= up_to(3) < slow; end
  recv_time h (.*);
  // hard: the largest case, and something was read again on the way
  int unsigned c = 0; initial begin hard = 0; last = 0; end
  always_ff @(posedge clk) begin c <= c + 1; if (rst || !h.all) last <= c + 1; hard <= !rst && (hard || (h.all && h.was && msgs_i == 4'hA && lines_i == 4'hA)); end
endmodule
`endif
