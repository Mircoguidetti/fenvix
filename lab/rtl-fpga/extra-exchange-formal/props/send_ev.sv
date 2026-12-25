// fnxs_send, original file, real sizes: what send_ind.sv does not say. By induction (short, nothing inside has to be known) and, with STALL, from the reset.
// - error 1 for every answer of a write which is not "ok"; the counters of the events
// - `head` (what I have read) is asked to be told again when a quarter of the ring has gone by (SCAMBIO.md, §3)
// - STALL: the data are offered although the bus never takes an address (AXI4: WVALID does not wait for AWREADY)
module send_ev (
  input logic clk, rst, on, tx_v, tx_self, tx_ultima, cr_v, m_awready, m_wready, m_bvalid, input logic [2:0] me, input logic [3:0] ring_a, wp, input logic [15:0] session, credit_wait,
  input logic [8:0] active, input logic [8:0][63:0] ring, bell, input logic [7:0] tx_a, tx_riga, cr_a, input logic [15:0] tx_lotto, tx_corsa, cr_lotto, input logic [31:0] tx_k,
  input logic [511:0] tx_d, input logic [8:0][23:0] head_to, head_from, input logic [1:0] m_bresp
);
  logic e_bresp, n_message, n_line, n_credits_only, n_bell, m_awvalid, m_wvalid, m_wlast; logic [63:0] m_awaddr, m_wstrb; logic [7:0] m_awlen; logic [511:0] m_wdata;
  /* verilator lint_off PINMISSING */
  fnxs_send dut (.*, .quiet(), .idle(), .tx_pronto(), .self_v(), .self_lot(), .self_run(), .self_k(), .self_line(), .self_last(), .self_d(), .cr_pronto(), .tail_to(), .e_off(), .e_lot(), .n_full());
  logic started = 1'b0; logic [3:0] wp_q, ra_q; logic [8:0] act_q;
  always_ff @(posedge clk) begin started <= 1'b1; wp_q <= wp; act_q <= active; ra_q <= ring_a; end
  always_comb begin
    assume (rst == !started && wp < 4'd9 && active[wp] && ring_a >= 4'd9 && ring_a <= 4'd15);
    if (started) assume (wp == wp_q && active == act_q && ring_a == ra_q);
  end
`ifdef STALL
  // the first address, a bell, waits for ever: its beat is offered within 5 cycles all the same
  logic [5:0] w;
  always_comb begin assume (!m_awready && !m_bvalid && !tx_v && !cr_v); if (started) assume (on); end
  always_ff @(posedge clk) w <= rst || !m_awvalid ? 6'd0 : w == '1 ? w : w + 6'd1;
  logic seen; always_ff @(posedge clk) seen <= !rst && (seen || m_wvalid);
  always_comb if (started && w >= 6'd5) a_w_free: assert (seen || m_wvalid);
  always_comb if (started && w >= 6'd5) c_w_free: cover (seen);
`else
  logic q_on, q_b, q_line, q_new; logic [1:0] q_es; logic [3:0] q_p;
  always_ff @(posedge clk) begin
    q_on <= on && !rst; q_b <= !rst && m_bvalid && m_bresp != 0;
    q_line <= !rst && on && dut.g_v && !dut.g_bell && !dut.g_first && (!m_wvalid || m_wready);
    q_new <= !m_awvalid || m_awready; q_es <= dut.es; q_p <= dut.e_p;
  end
  // the new address of this cycle
  wire bell_now = m_awvalid && q_new && q_es == 2'd1;
  wire [23:0] behind = head_from[wp] - dut.head_told[wp];
  logic late1, late2;                           // for one, two cycles in a row what I have read and not told is a quarter of the ring or more, and wp has no bell being issued
  wire late = on && !rst && behind >= (24'd1 << ring_a) >> 2 && !(dut.es == 2'd1 && dut.e_p == wp);
  always_ff @(posedge clk) begin late1 <= late; late2 <= late && late1; end
  always_comb if (started) begin
    a_e_bresp: assert (e_bresp == q_b);
    a_n_line: assert (n_line == q_line);
    if (q_on) a_n_bell: assert (n_bell == bell_now);
    a_n_only: assert (!n_credits_only || n_message);
    if (late2 && on) a_head_asked: assert (dut.to_ring[wp]);
  end
`endif
endmodule
