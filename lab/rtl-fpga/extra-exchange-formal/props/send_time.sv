// fnxs_send, original file: it does not get stuck. Bounded check from the reset.
// Two participants, 1 and the host (8), with rings of 4 lines only, so that the sender has to wait for room: up to three lots of 1-3 lines, one after the other, and
// two credits. A reader gives back a ring within RD cycles from the bell. The bus waits at most one cycle for every address and every beat, BRESP comes up to 3 cycles later.
// By cycle TN (the slowest of 120,000 runs at random, sim/time_tb.sv, needs 115) every line and every credit has gone out and has been announced by a bell. (Bursts and wrap of so short a ring are not looked at here.)
`ifndef TN
`define TN 122
`endif
`ifndef RD
`define RD 4
`endif
module send_time (
  input logic clk, rst, aw_wait, w_wait, b_wait, rd_wait, input logic [1:0] n_lots, input logic [2:0] lot_who, input logic [2:0][1:0] lot_n, input logic [1:0] cr_who, input logic [1:0][3:0] cr_at
);
  logic started = 1'b0, p_aw, p_w; logic [6:0] now; logic [1:0] p_b; logic [2:0] p_rd;
  wire [18:0] choice = {n_lots, lot_who, lot_n, cr_who, cr_at};
  logic [18:0] cq;
  always_ff @(posedge clk) begin started <= 1'b1; now <= rst ? 7'd0 : now + 7'(now != '1); cq <= choice; end
  always_comb begin
    assume (rst == !started && n_lots != 0);
    if (started) assume (choice == cq);
    for (int i = 0; i < 3; i++) assume (lot_n[i] != 0);
`ifdef NL                                       // one case at a time: together they are all the cases (the lots which are not sent do not count)
    assume (n_lots == 2'(`NL) && {lot_who[2] && n_lots > 2'd2, lot_who[1] && n_lots > 2'd1, lot_who[0]} == 3'(`WHO));
`endif
  end
  function automatic logic [7:0] name(input logic i); name = i ? 8'd255 : 8'd1; endfunction
  wire on = !rst && now != 0;
  logic [8:0][63:0] ring, bell; always_comb for (int p = 0; p < 9; p++) begin ring[p] = {38'd1, 4'(p), 22'd0}; bell[p] = {38'd1, 4'(p), 22'h200000}; end
  logic quiet, idle, tx_pronto, self_v, self_last, cr_pronto, e_bresp, e_off, e_lot, n_message, n_line, n_credits_only, n_bell, n_full, m_awvalid, m_wvalid, m_wlast;
  logic [63:0] m_awaddr, m_wstrb; logic [7:0] m_awlen, self_line; logic [511:0] m_wdata, self_d; logic [15:0] self_lot, self_run; logic [31:0] self_k; logic [8:0][23:0] tail_to, head_to;
  // the machine: the lots one after the other, a line in every cycle in which it can; the two credits from their moment on
  logic [1:0] lot, ln; logic [1:0] cr_n;
  wire tx_v = on && lot < n_lots;
  wire cr_v = on && cr_n < 2'd2 && now >= 7'(cr_at[cr_n[0]]);
  wire last = ln + 2'd1 == lot_n[lot];
  wire m_awready = !(aw_wait && !p_aw), m_wready = !(w_wait && !p_w);
  logic [5:0] n_b; wire m_bvalid = n_b != 0 && !(b_wait && p_b != 2'd3);
  fnxs_send dut (.me(3'd0), .ring_a(4'd2), .session(16'd7), .active(9'h102), .credit_wait(16'd4), .tx_v(tx_v && tx_pronto), .tx_self(1'b0), .tx_a(name(lot_who[lot])), .tx_riga(8'(ln)), .tx_lotto(16'(lot)),
    .tx_corsa(16'd1), .tx_k(32'd1), .tx_ultima(last), .tx_d(512'({4'hA, lot, ln})), .cr_a(name(cr_who[cr_n[0]])), .cr_lotto(16'(cr_n)), .head_from('0), .m_bresp(2'd0), .*);
  // the bus: which bursts are bells, in order
  logic [15:0] kind, who_k; logic [3:0] kw, kr; logic was;
  wire raise = m_awvalid && !was, wb = m_wvalid && m_wready;
  wire is_bell = raise && kw == kr ? m_awaddr[21] : kind[kr], is_p = raise && kw == kr ? m_awaddr[25] : who_k[kr];
  logic in_msg; logic [7:0] left; logic [3:0] lines_out, cr_out; logic [1:0][23:0] pos, told;
  always_ff @(posedge clk)
    if (rst) begin
      lot <= '0; ln <= '0; cr_n <= '0; p_aw <= 1'b0; p_w <= 1'b0; p_b <= '0; n_b <= '0; kw <= '0; kr <= '0; was <= 1'b0; in_msg <= 1'b0; lines_out <= '0; cr_out <= '0; pos <= '0; told <= '0; head_to <= '0; p_rd <= '0;
    end else begin
      if (tx_v && tx_pronto) begin ln <= last ? 2'd0 : ln + 2'd1; if (last) lot <= lot + 2'd1; end
      if (cr_v && cr_pronto) cr_n <= cr_n + 2'd1;
      p_aw <= aw_wait && !p_aw; p_w <= w_wait && !p_w; p_b <= n_b != 0 && !m_bvalid ? p_b + 2'd1 : 2'd0;
      n_b <= n_b + 6'(wb && m_wlast) - 6'(m_bvalid); was <= m_awvalid && !m_awready;
      if (raise) begin kind[kw] <= m_awaddr[21]; who_k[kw] <= m_awaddr[25]; kw <= kw + 4'd1; end
      if (wb && m_wlast) kr <= kr + 4'd1;
      if (wb && is_bell) told[is_p] <= m_wdata[23:0];
      if (wb && !is_bell) begin
        pos[is_p] <= pos[is_p] + 24'd1;
        if (!in_msg) begin in_msg <= m_wdata[135:128] != 0; left <= m_wdata[135:128]; cr_out <= cr_out + m_wdata[139:136]; end
        else begin left <= left - 8'd1; lines_out <= lines_out + 4'd1; if (left == 8'd1) in_msg <= 1'b0; end
      end
      // the readers
      p_rd <= (head_to[1] != told[0] || head_to[8] != told[1]) && rd_wait && p_rd != 3'(`RD) ? p_rd + 3'd1 : 3'd0;
      if (!(rd_wait && p_rd != 3'(`RD))) begin head_to[1] <= told[0]; head_to[8] <= told[1]; end
    end
  wire [3:0] lines_in = 4'(lot_n[0]) + (n_lots > 2'd1 ? 4'(lot_n[1]) : 4'd0) + (n_lots > 2'd2 ? 4'(lot_n[2]) : 4'd0);
  wire all = lines_out == lines_in && cr_out == 4'd2 && told == pos && !in_msg;
  logic full; always_ff @(posedge clk) full <= !rst && (full || n_full);
  always_comb if (started) begin
    if (now >= 7'(`TN)) a_all_out: assert (all);
`ifdef COVER
    c_full: cover (all && full && lines_in == 4'd9);
    c_late: cover (now == 7'(`TN - 6) && !all);
`endif
  end
endmodule
