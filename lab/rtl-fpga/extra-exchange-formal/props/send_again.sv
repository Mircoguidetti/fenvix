// fnxs_send, original file: the bell of every active participant is asked again, for ever, at least once every 512 cycles for each active participant (+ 9).
// By induction. Only the timer is looked at: from `again` to the bus see send_time.sv.
module send_again (
  input logic clk, rst, on, tx_v, tx_self, tx_ultima, cr_v, m_awready, m_wready, m_bvalid, input logic [2:0] me, input logic [3:0] ring_a, wp, input logic [15:0] session, credit_wait,
  input logic [8:0] active, input logic [8:0][63:0] ring, bell, input logic [7:0] tx_a, tx_riga, cr_a, input logic [15:0] tx_lotto, tx_corsa, cr_lotto, input logic [31:0] tx_k,
  input logic [511:0] tx_d, input logic [8:0][23:0] head_to, head_from, input logic [1:0] m_bresp
);
  /* verilator lint_off PINMISSING */
  fnxs_send dut (.*, .quiet(), .idle(), .tx_pronto(), .self_v(), .self_lot(), .self_run(), .self_k(), .self_line(), .self_last(), .self_d(), .cr_pronto(), .tail_to(), .e_bresp(), .e_off(), .e_lot(),
    .n_message(), .n_line(), .n_credits_only(), .n_bell(), .n_full(), .m_awvalid(), .m_awaddr(), .m_awlen(), .m_wvalid(), .m_wdata(), .m_wstrb(), .m_wlast());
  logic started = 1'b0; logic [3:0] wp_q; logic [8:0] act_q;
  always_ff @(posedge clk) begin started <= 1'b1; wp_q <= wp; act_q <= active; end
  always_comb begin
    assume (rst == !started && wp < 4'd9 && active[wp] && !(&active));      // myself is never active
    if (started) assume (wp == wp_q && active == act_q);
  end
  // off: how far a participant is from the one the search looks at now (0-8); n: active participants; ahead: those met up to wp, wp included
  function automatic logic [3:0] off(input logic [3:0] p); off = p >= dut.rr_again ? p - dut.rr_again : p + 4'd9 - dut.rr_again; endfunction
  logic [3:0] n, ahead; logic near; logic [12:0] since;
  always_comb begin
    n = '0; ahead = '0; near = 1'b0;
    for (int p = 0; p < 9; p++) if (active[p]) begin
      n = n + 4'd1; if (off(4'(p)) <= off(wp)) ahead = ahead + 4'd1;
      if (10'(off(4'(p))) + 10'(dut.repeat_timer) <= 10'd8) near = 1'b1;
    end
  end
  // since: cycles from the last time the search stopped at wp, or from the turn-on
  always_ff @(posedge clk) since <= dut.clear || (dut.search && dut.rr_again == wp) ? 13'd0 : since + 13'd1;
  // each end of the timer serves one active participant
  wire [12:0] left = 13'(ahead - 4'(dut.search)) * 13'd512 + 13'd10 - 13'(dut.repeat_timer);
  logic p_hit; always_ff @(posedge clk) p_hit <= !dut.clear && dut.search && dut.rr_again == wp;
  wire bell_goes = dut.es == 2'd1 && dut.issue_ok && dut.e_p == wp;
  logic p_goes; always_ff @(posedge clk) p_goes <= bell_goes;
  always_comb if (started) begin
    i_rr: assert (dut.rr_again < 4'd9);
    if (dut.search) i_near: assert (near);
    i_left: assert (since <= 13'(n) * 13'd512 + 13'd11 && 14'(since) + 14'(left) <= 14'(n) * 14'd512 + 14'd11 && left <= 13'd4106);
    a_again: assert (since <= 13'(n) * 13'd512 + 13'd11);
    if (p_hit && !p_goes) a_asks: assert (dut.again[wp]);
  end
endmodule
