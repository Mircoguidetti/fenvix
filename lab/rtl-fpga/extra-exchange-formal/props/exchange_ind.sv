// fnxs_exchange, original file: what it adds around the sender and the receiver (registers, the way back to myself, the merge of lines and credits).
// The sender and the receiver are stubs with free outputs (exchange_stubs.sv); the few assumptions on them are properties proved in send_ind and recv_ind.
module exchange_ind (
  input logic clk, rst, tx_v, tx_ultima, cr_v, rx_pronto, c_req, c_we, pick,
  input logic [7:0] tx_a, tx_riga, cr_a, input logic [15:0] tx_lotto, tx_corsa, cr_lotto, input logic [31:0] tx_k, c_wd, input logic [511:0] tx_d,
  input logic [6:0] c_addr, wa, input logic [2:0] wc,
  input logic m_awready, m_wready, m_bvalid, m_arready, m_rvalid, m_rlast, input logic [15:0] m_bid, m_rid, input logic [1:0] m_bresp, m_rresp, input logic [511:0] m_rdata
);
  logic tx_pronto, cr_pronto, rx_v, rx_ultima, cred_v, m_awvalid, m_wvalid, m_wlast, m_bready, m_arvalid, m_rready;
  logic [15:0] rx_lotto, rx_corsa, cred_lotto, m_awid, m_arid; logic [31:0] rx_k, c_rd; logic [7:0] rx_riga, m_awlen, m_arlen; logic [511:0] rx_d, m_wdata;
  logic [63:0] m_awaddr, m_wstrb, m_araddr; logic [2:0] m_awsize, m_arsize; logic [1:0] m_awburst, m_arburst;
  fnxs_exchange dut (.*);
  logic started = 1'b0; logic [6:0] wa_q; logic [2:0] wc_q;
  always_ff @(posedge clk) begin started <= 1'b1; wa_q <= wa; wc_q <= wc; end
  always_comb begin assume (rst == !started); if (started) assume (wa == wa_q && wc == wc_q); end
  logic p_rst, p_on, p2_on, p_quiet, p_stopped;
  always_ff @(posedge clk) begin p_rst <= rst; p_on <= dut.on && !rst; p2_on <= p_on; p_quiet <= dut.quiet_m && dut.quiet_r; p_stopped <= dut.stopped; end

  // ================================================================ the two modules inside, as proved in send_ind and recv_ind
  // sender: a_self, a_self_d. Which line of mine is right is decided there; here `ok` is any choice made when the line enters
  wire self_in = tx_v && tx_pronto && tx_a == {5'd0, dut.me};
  logic s_v; logic [584:0] s_l;                // the line which has just entered
  always_ff @(posedge clk) begin s_v <= self_in && dut.on && !rst; s_l <= {tx_corsa, tx_lotto, tx_k, tx_riga, tx_ultima, tx_d}; end
  wire [584:0] self_l = {dut.self_run, dut.self_lot, dut.self_k, dut.self_line, dut.self_last, dut.self_d};
  wire [584:0] o_l = {dut.o_run, dut.o_lot, dut.o_k, dut.o_line, dut.o_last, dut.o_d};
  wire [584:0] rx_l = {rx_corsa, rx_lotto, rx_k, rx_riga, rx_ultima, rx_d};
  always_comb begin
    if (dut.self_v) assume (s_v && self_l == s_l);
    if (started && !p_on) assume (!dut.m_tx_ready && !dut.o_v && !dut.rc_v);      // cleared (a credit can be taken already in the first cycle on)
    if (!dut.on) assume (!dut.m_cr_ready);                                                          // a_cr_off
    if (dut.quiet_m) assume (!dut.on); if (dut.quiet_r) assume (!dut.on);
    if (started && p_quiet && !dut.on && !p_on) assume (dut.quiet_m && dut.quiet_r);                                           // a_quiet_stays
  end
  // receiver: a_o_stable, a_cred_stable
  logic w_o, w_c; logic [584:0] was_o; logic [15:0] was_c;
  always_ff @(posedge clk) begin w_o <= dut.o_v && !dut.o_ready && dut.on && !rst; was_o <= o_l; w_c <= dut.rc_v && dut.cr_local && dut.on && !rst; was_c <= dut.rc_lot; end
  always_comb begin if (w_o) assume (dut.o_v && o_l == was_o); if (w_c) assume (dut.rc_v && dut.rc_lot == was_c); end

  // ================================================================ lines: nothing lost, nothing twice, order kept
  // the queue towards myself: one line is followed; the places before it come out before it, those after it after it
  logic [4:0] n_q; assign n_q = dut.lw - dut.lr;
  logic in_q; logic [4:0] at; logic [584:0] t_l;
  logic wrx, wrx_self, wrx_mine, w_stall; logic [584:0] was_rx, was_in;
  logic [584:0] t_lq; always_ff @(posedge clk) t_lq <= t_l;
  wire goes_self = dut.l_takes, goes_o = dut.o_v && dut.o_ready;
  always_ff @(posedge clk) begin
    if (rst || !dut.on) in_q <= 1'b0;
    else if (!in_q && dut.self_v && pick) begin in_q <= 1'b1; at <= dut.lw; t_l <= self_l; end
    else if (goes_self && dut.lr == at) in_q <= 1'b0;
    wrx <= dut.on && !rst && (goes_self || goes_o); wrx_self <= goes_self; wrx_mine <= goes_self && in_q && dut.lr == at; was_in <= o_l;
    w_stall <= rx_v && !rx_pronto && dut.on && !rst; was_rx <= rx_l;
  end
  always_comb if (started) begin
    i_q: assert ((!dut.l_room || n_q <= 5'd12) && 6'(n_q) + 6'(s_v) <= 6'd14 && (p_on || p_rst || !dut.l_room) && (p_on || (!rx_v && !cred_v && n_q == 0)));
    i_sv: assert (!s_v || p_on);
    if (in_q) i_t: assert (5'(at - dut.lr) < n_q && dut.lf[at[3:0]] == t_l && p_on);
    a_q_room: assert (n_q <= 5'd16 && (!dut.self_v || n_q < 5'd16));                       // the queue never overflows
    a_one: assert (!(goes_self && goes_o));
    if (w_stall) a_rx_stable: assert (rx_v && rx_l == was_rx);
    if (!w_stall && !p_rst && started) a_rx_from: assert (rx_v == wrx || !p_on);  // a line comes out only if it left the queue or the receiver, and every one that left comes out
    if (wrx && wrx_mine) a_rx_self: assert (rx_v && rx_l == t_lq);
    if (wrx && !wrx_self) a_rx_o: assert (rx_v && rx_l == was_in);
    if (goes_o) a_self_first: assert (n_q == 0);
    if (!p_on) a_off: assert (!rx_v && !cred_v && !(tx_pronto && !dut.on) && !(cr_pronto && !dut.on));
  end
  // the lines for the others go to the sender as they are, in the cycle in which the machine sees them taken
  always_comb if (started && tx_v && tx_pronto) a_tx: assert (dut.on && dut.sender.tx_v && dut.m_tx_ready && {dut.sender.tx_a, dut.sender.tx_riga, dut.sender.tx_lotto, dut.sender.tx_corsa, dut.sender.tx_k, dut.sender.tx_ultima, dut.sender.tx_d}
                                    == {tx_a, tx_riga, tx_lotto, tx_corsa, tx_k, tx_ultima, tx_d} && dut.sender.tx_self == (tx_a == {5'd0, dut.me}));
  always_comb if (started && !(tx_v && tx_pronto)) a_tx_no: assert (!dut.sender.tx_v);

  // ================================================================ credits: one in, one out
  wire c_mine = cr_v && cr_pronto && cr_a == {5'd0, dut.me}, c_rc = dut.rc_v && dut.receiver.cred_pronto;
  logic wc1, wc2; logic [15:0] wc_l, wr_l;
  always_ff @(posedge clk) begin wc1 <= c_mine && dut.on && !rst; wc2 <= c_rc && dut.on && !rst; wc_l <= cr_lotto; wr_l <= dut.rc_lot; end
  always_comb if (started) begin
    a_cr_one: assert (!(c_mine && c_rc && dut.on));
    a_cr_out: assert (cred_v == (wc1 || wc2));
    if (wc1) a_cr_mine: assert (cred_lotto == wc_l);
    if (wc2) a_cr_rc: assert (cred_lotto == wr_l);
    if (cr_v && cr_pronto && !c_mine) a_cr_send: assert (dut.sender.cr_v && dut.m_cr_ready && dut.sender.cr_a == cr_a && dut.sender.cr_lotto == cr_lotto);
    else a_cr_no: assert (!(dut.sender.cr_v && dut.m_cr_ready));
  end

  // ================================================================ registers
  wire wr = c_req && c_we;
  logic pw, pw_ref; logic [6:0] pa; logic [31:0] pd; logic p_req; logic [6:0] p_err, p_ev; logic [31:0] p_cnt; logic p_nv; logic p_turn;
  wire [3:0] wp_ = {1'b0, wc} + 4'd1;          // participants 1-8 (and 0 with the same code)
  wire [1055:0] cfg = {dut.me, dut.ring_a, dut.session, dut.my_bell, dut.active_r, dut.ring_write[wp_], dut.ring_read[wp_], dut.bell[wp_]};
  logic [1055:0] p_cfg;
  always_ff @(posedge clk) begin
    pw <= wr && !rst; pa <= c_addr; pd <= c_wd; p_req <= c_req && !rst; p_err <= dut.errors; p_ev <= dut.events_e; p_cnt <= dut.counters[wc]; p_nv <= dut.events_n[wc]; p_cfg <= cfg;
    p_turn <= wr && !rst && c_addr == 7'd2 && c_wd[0] && !dut.on;
  end
  always_comb if (started) begin
    // on and off
    if (dut.on && !p_on) begin a_on_clean: assert (p_quiet && p_stopped && p_turn); a_on_zero: assert (dut.errors == 0 && dut.counters[wc] == 0); end
    if (!dut.on && p_on) a_off_asked: assert (pw && pa == 7'd2 && !pd[0]);
    if (dut.stopped) a_stopped: assert (!dut.on && dut.quiet_m && dut.quiet_r);
    // the configuration does not move while on
    if (p_on) a_cfg: assert (cfg == p_cfg);
    a_not_me: assert (!dut.active[{1'b0, dut.me}] && (dut.active | (9'd1 << dut.me)) == (dut.active_r | (9'd1 << dut.me)));
    // errors: every one is seen, stays until it is cleared; the refused writes are error 0
    if (!p_rst && !(dut.on && !p_on)) begin
      a_err: assert (dut.errors[6:1] == ((p_err[6:1] & ~(pw && pa == 7'd4 ? pd[6:1] : 6'd0)) | p_ev[6:1]));
      a_err0: assert (dut.errors[0] == ((p_err[0] && !(pw && pa == 7'd4 && pd[0])) || (pw && p_on && pa != 7'd2 && pa != 7'd4 && pa != 7'd7) || (p_turn && !p_stopped)));
      a_count: assert (dut.counters[wc] == p_cnt + 32'(p_nv));
    end
    a_bus: assert (m_awsize == 3'd6 && m_arsize == 3'd6 && m_awburst == 2'd1 && m_arburst == 2'd1 && m_bready && m_rready && m_awid == 0 && m_arid[15:5] == 0);
  end
  // what was written is read back: `wa` is any address of the table which holds a value
  wire [3:0] wap = wa[6:3] - 4'd4;
  wire holds = wa == 7'd5 || wa == 7'd6 || wa == 7'd7 || wa == 7'd8 || wa == 7'd9 || (wa[6:3] >= 4'd4 && wap <= 4'd8 && wa[2:0] != 3'd7);
  wire [31:0] mask = wa == 7'd5 ? 32'h00000F07 : wa == 7'd6 ? 32'h0000FFFF : wa >= 7'd32 && wa[2:0] == 3'd6 ? 32'd1 : '1;
  logic kept; logic [31:0] val, p_val; logic p_kept;
  always_ff @(posedge clk) begin
    if (rst) kept <= 1'b0;
    else if (wr && c_addr == wa && (!dut.on || wa == 7'd7)) begin kept <= 1'b1; val <= c_wd & mask; end
    p_val <= val; p_kept <= kept;
  end
  function automatic logic [31:0] reg_now(input logic [6:0] a);
    reg_now = a == 7'd5 ? {20'd0, dut.ring_a, 5'd0, dut.me} : a == 7'd6 ? {16'd0, dut.session} : a == 7'd7 ? {dut.credit_wait, dut.cadence} : a == 7'd8 ? dut.my_bell[31:0] : a == 7'd9 ? dut.my_bell[63:32]
            : a[2:0] == 0 ? dut.ring_write[wap][31:0] : a[2:0] == 1 ? dut.ring_write[wap][63:32] : a[2:0] == 2 ? dut.ring_read[wap][31:0] : a[2:0] == 3 ? dut.ring_read[wap][63:32]
            : a[2:0] == 4 ? dut.bell[wap][31:0] : a[2:0] == 5 ? dut.bell[wap][63:32] : {31'd0, dut.active_r[wap]}; endfunction
  always_comb if (started && holds) begin
    if (kept) i_reg: assert (reg_now(wa) == val);
    if (p_req && p_kept && pa == wa) a_read: assert (c_rd == p_val);
  end
  logic p_st, p_id; always_ff @(posedge clk) begin p_st <= dut.stopped; p_id <= dut.idle; end
  always_comb if (started && p_req) begin
    if (pa == 7'd0) a_r0: assert (c_rd == 32'h464E5853); if (pa == 7'd1) a_r1: assert (c_rd == 1); if (pa == 7'd2) a_r2: assert (c_rd == 32'(p_on));
    if (pa == 7'd3) a_r3: assert (c_rd == {29'd0, p_id, p_st, p_on}); if (pa == 7'd4) a_r4: assert (c_rd == 32'(p_err)); if (pa == {4'd2, wc}) a_rc: assert (c_rd == p_cnt);
  end
`ifdef COVER
  // the proof is not empty: from the reset, with every assumption in force, these things do happen
  logic was_on; always_ff @(posedge clk) was_on <= !rst && (was_on || dut.on);
  always_comb if (started) begin
    c_full: cover (n_q == 5'd14);                                                // the queue as full as it gets
    c_self: cover (wrx && wrx_mine); c_other: cover (wrx && !wrx_self);   // both ways out
    c_wait: cover (dut.o_v && n_q != 0 && rx_v && rx_pronto);
    c_cr_wait: cover (w_c && c_rc);                                               // a credit which had to wait for one of mine
    c_again: cover (was_on && !p_on && dut.on);                                  // off, stopped, on again
    c_refused: cover (dut.errors[0] && dut.on);
  end
`endif
endmodule
