// fnxs_send, original file and original sizes: proof by induction. The harness looks inside the module (names dut.*) to say what is true in every
// reachable state (i_* properties); what matters to the outside is in the a_* properties, which look only at the ports and at the ghosts.
// Environment: as in send_props.sv, with every size the contract allows: rings of 2^9-2^15 lines, lots of 1-255 lines, any participants.
`ifndef BB
`define BB 9
`endif
module send_ind (
  input logic clk, rst, on, tx_v, tx_ultima, cr_v, m_awready, m_wready, m_bvalid, pick,
  input logic [7:0] tx_a, tx_riga, cr_a, input logic [15:0] tx_lotto, tx_corsa, cr_lotto, input logic [31:0] tx_k, input logic [511:0] tx_d,
  input logic [1:0] m_bresp, input logic [8:0][23:0] head_to, head_from,
  input logic [2:0] me, input logic [3:0] ring_a, wp, input logic [15:0] session, credit_wait, input logic [8:0] active, input logic [37:0] high
);
  localparam int BB = `BB;
  logic [8:0][63:0] ring, bell;
  always_comb for (int p = 0; p < 9; p++) begin ring[p] = {high, 4'(p), 22'd0}; bell[p] = {high, 4'(p), 22'h200000}; end
  logic quiet, idle, tx_pronto, self_v, self_last, cr_pronto, e_bresp, e_off, e_lot, n_message, n_line, n_credits_only, n_bell, n_full;
  logic m_awvalid, m_wvalid, m_wlast; logic [63:0] m_awaddr, m_wstrb; logic [7:0] m_awlen; logic [511:0] m_wdata, self_d;
  logic [15:0] self_lot, self_run; logic [31:0] self_k; logic [7:0] self_line; logic [8:0][23:0] tail_to;
  wire tx_self = tx_a == {5'd0, me};
  wire tx = tx_v && tx_pronto, cr = cr_v && cr_pronto;
  fnxs_send #(.BB(BB)) dut (.tx_v(tx), .*);

  // ================================================================ environment
  logic started = 1'b0, p_on, p_quiet;
  always_ff @(posedge clk) begin started <= 1'b1; p_on <= on && !rst; p_quiet <= quiet; end
  logic [2:0] me_q; logic [3:0] ring_q, wp_q; logic [15:0] ses_q, cw_q; logic [8:0] act_q; logic [37:0] high_q;
  always_ff @(posedge clk) begin me_q <= me; ring_q <= ring_a; wp_q <= wp; ses_q <= session; cw_q <= credit_wait; act_q <= active; high_q <= high; end
  always_comb begin
    if (started) assume (me == me_q && ring_a == ring_q && wp == wp_q && session == ses_q && credit_wait == cw_q && active == act_q && high == high_q);
    assume (rst == !started);
    assume (ring_a >= 4'd9 && ring_a <= 4'd15);
    assume (!active[me] && wp < 4'd9 && active[wp]);
    if (!started) assume (!on);
    if (started && on && !p_on) assume (p_quiet);
    if (cr_v) assume (cr_a != {5'd0, me});
  end
  wire start = on && !p_on;
  wire [23:0] ring_size = 24'd1 << ring_a;
  // the registers of the module that `clear` resets are either at work (p_on) or cleared; cleared and with the bus empty is a good starting point too
  wire work = started && (p_on || quiet || start);

  // ================================================================ ports: addresses, and the queue of the bursts waiting for their data
  logic was_aw; logic [63:0] was_awaddr; logic [7:0] was_awlen;
  always_ff @(posedge clk) begin was_aw <= !rst && m_awvalid && !m_awready; was_awaddr <= m_awaddr; was_awlen <= m_awlen; end
  wire raise = m_awvalid && !was_aw;
  wire [3:0] a_p = m_awaddr[25:22];
  wire a_bell = m_awaddr[21];
  wire [14:0] a_i = m_awaddr[20:6];
  wire [23:0] a_after = 24'(a_i) + 24'(m_awlen) + 24'd1;
  wire a_ours = raise && a_p == wp;
  typedef struct packed { logic bell; logic [3:0] p; logic [7:0] len; logic [23:0] pos; logic first; logic [8:0] rest; } burst_t;
  logic [23:0] aw_pos;
  wire [23:0] aw_pos_n = a_ours && !a_bell ? aw_pos + 24'(m_awlen) + 24'd1 : aw_pos;
  // `first` and `rest` (lines of the same message still without an address) are taken from the module when the address appears
  wire [3:0] last_f = dut.fw - 4'd1;
  localparam int FC = 48, FW = FC + BB, FB = FW + 7;           // fields of dut.ff: content, line, beats, first, bell
  wire [FB+1:0] last_ff = dut.ff[last_f[2:0]];
  burst_t q_in;
  always_comb begin q_in.bell = a_bell; q_in.p = a_p; q_in.len = m_awlen; q_in.pos = aw_pos; q_in.first = last_ff[FB]; q_in.rest = dut.es == 2'd2 && p_on ? dut.e_rest : 9'd0; end
  burst_t fifo [0:15]; logic [3:0] qr; logic [4:0] q_n;
  wire wb = m_wvalid && m_wready;
  logic [6:0] n_aw, n_wl, n_out; logic [7:0] beat;
  always_ff @(posedge clk) begin
    if (rst) begin qr <= '0; q_n <= '0; n_aw <= '0; n_wl <= '0; n_out <= '0; beat <= '0; end
    else begin
      if (raise) fifo[qr + q_n[3:0]] <= q_in;
      q_n <= q_n + 5'(raise) - 5'(wb && m_wlast);
      if (wb && m_wlast) qr <= qr + 4'd1;
      if (wb) beat <= m_wlast ? 8'd0 : beat + 8'd1;
      n_aw <= n_aw + 7'(m_awvalid && m_awready) - 7'(m_bvalid); n_wl <= n_wl + 7'(wb && m_wlast) - 7'(m_bvalid);
      n_out <= n_out + 7'(raise) - 7'(m_bvalid);
    end
    if (rst || start) aw_pos <= '0; else aw_pos <= aw_pos_n;
  end
  always_comb if (m_bvalid) assume (started && n_aw != 0 && n_wl != 0);
  // the queue with the burst that is appearing now
  burst_t F [0:15];
  always_comb for (int j = 0; j < 16; j++) F[j] = 5'(j) < q_n ? fifo[qr + 4'(j)] : q_in;
  wire burst_t cur = F[0];

  // ================================================================ group 1: the bus, always (also while it finishes after a turn-off)
  wire [3:0] f_n = dut.fw - dut.fr;
  wire k_w = m_wvalid && m_wlast, k_s = dut.s_v && dut.s_last;
  wire [4:0] x_s = 5'(k_w), x_g = x_s + 5'(k_s), x_f = x_g + 5'(dut.g_v);
  wire [7:0] b_s = m_wvalid ? (m_wlast ? 8'd0 : beat + 8'd1) : beat;
  wire [7:0] b_g = dut.s_v ? (dut.s_last ? 8'd0 : b_s + 8'd1) : b_s;
  always_comb if (started) begin
    i_out: assert (7'(dut.outstanding) == n_aw && 8'(n_aw) + 8'(m_awvalid) <= 8'd32);
    i_count: assert (n_aw + 7'(m_awvalid) == n_out + 7'(raise));
    i_was: assert (!was_aw || (m_awvalid && m_awaddr == was_awaddr && m_awlen == was_awlen));
    i_fn: assert (f_n <= 4'd8);
    i_list: assert (q_n + 5'(raise) == x_f + 5'(f_n));
    i_wl: assert (n_out == n_wl + 7'(q_n));
    if (raise) i_new: assert (f_n != 0 || dut.g_v);
    if (m_wvalid) i_w: assert (m_wlast == (beat == F[0].len) && beat <= F[0].len);
    if (m_wvalid) i_wbell: assert (m_wstrb == (F[0].bell ? 64'hFF << {me, 3'd0} : '1));
    if (dut.s_v) i_s: assert (dut.s_last == (b_s == F[x_s].len) && b_s <= F[x_s].len && dut.s_bell == F[x_s].bell && dut.s_first == (F[x_s].first && b_s == 0));
    if (dut.g_v) i_g: assert (dut.g_rest != 0 && 9'(b_g) + 9'(dut.g_rest) == 9'(F[x_g].len) + 9'd1 && dut.g_bell == F[x_g].bell && dut.g_first == (F[x_g].first && b_g == 0));
    else i_gn: assert (b_g == 0);
  end
  for (genvar i = 0; i < 8; i++) begin : f
    wire [2:0] a = dut.fr[2:0] + 3'(i);
    wire [FB+1:0] e = dut.ff[a];
    always_comb if (started && 4'(i) < f_n) begin
      i_ff: assert (8'(e[FW +: 7]) == F[x_f + 5'(i)].len + 8'd1 && e[FW +: 7] != 0 && e[FW +: 7] <= 7'd64 && e[FB+1] == F[x_f + 5'(i)].bell && e[FB] == F[x_f + 5'(i)].first);
    end
  end
  for (genvar j = 0; j < 12; j++) begin : l
    always_comb if (started && 5'(j) < q_n + 5'(raise)) begin
      i_bell1: assert (!F[j].bell || (F[j].len == 0 && !F[j].first && F[j].rest == 0));
    end
  end

  // ================================================================ group 2: the records on their way from the machine to the bus are well formed
  localparam int BL = 76 + BB, BM = 38 + BB;
  function automatic logic is_active(input logic [3:0] p); is_active = p < 4'd9 && active[p]; endfunction
  function automatic logic lot_ok(input logic [BL-1:0] l); lot_ok = is_active(l[BL-1 -: 4]) && l[BB +: 8] != 0; endfunction
  function automatic logic msg_ok(input logic [BM-1:0] m);     // {credits only, who, position, lines, first line in the buffer}
    msg_ok = is_active(m[BB+33 +: 4]) && (m[BM-1] ? m[BB +: 9] == 9'd1 : m[BB +: 9] >= 9'd2 && m[BB +: 9] <= 9'd256); endfunction
  wire [6:0] lots = dut.dw - dut.dr;
  wire [6:0] pipe = lots + 7'(dut.y3_end) + 7'(dut.y2_end) + 7'(dut.y1_end) + 7'(dut.i_v);
  wire [2:0] m_occ = dut.mw - dut.hr, m_todo = dut.mw - dut.mr;
  for (genvar i = 0; i < 64; i++) begin : lot
    wire [5:0] a = 6'(i) - dut.dr[5:0];
    always_comb if (started && 7'(a) < lots) i_lf: assert (lot_ok(dut.lf[i][32 +: BL]));
  end
  for (genvar i = 0; i < 4; i++) begin : msg
    wire [1:0] a = 2'(i) - dut.mr[1:0];
    always_comb if (started && 3'(a) < m_todo) i_mf: assert (msg_ok(dut.mf[i]));
  end
  always_comb if (started) begin
    i_pipe: assert (pipe <= 7'd63 && (!dut.tx_pronto || pipe <= 7'd62) && lots <= 7'd63);
    if (dut.y1_end) i_y1: assert (lot_ok(dut.y1_l));
    if (dut.y2_end) i_y2: assert (lot_ok(dut.y2_l));
    if (dut.y3_end) i_y3: assert (lot_ok(dut.y3_l));
    i_yv: assert ((!dut.y1_end || dut.y1_v) && (!dut.y2_end || dut.y2_v));
    if (dut.ps != 2'd0) begin
      i_tp: assert (is_active(dut.t_p));
      if (dut.t_data) i_tl: assert (lots != 0 && {dut.t_p, dut.t_l} == dut.front);
    end
    if (dut.ps[1]) i_lines: assert (dut.t_lines == (dut.t_data ? {1'b0, dut.t_n} + 9'd1 : 9'd1));
    i_room: assert (4'(m_occ) + 4'(dut.z_n) <= 4'd4 && m_todo <= m_occ);
    if (dut.z1_v) i_z1: assert (msg_ok(dut.z1_m));
    if (dut.z2_v) i_z2: assert (msg_ok(dut.z2_m));
    if (dut.z3_v) i_z3: assert (msg_ok(dut.z3_m));
    i_bells: assert (((dut.to_ring | dut.again) & ~active) == 0 && (dut.cr_expired & ~active) == 0);
    i_es: assert (dut.es != 2'd3);
    if (dut.es == 2'd1) i_ebell: assert (is_active(dut.e_p) && dut.e_base == bell[dut.e_p]);
    if (dut.es == 2'd2) i_eline: assert (is_active(dut.e_p) && dut.e_base == ring[dut.e_p] && dut.e_rest != 0 && dut.e_rest <= 9'd256);
  end
  for (genvar p = 0; p < 9; p++) begin : crd
    always_comb if (started) i_crn: assert (dut.cr_n[p] <= 5'd16 && (active[p] || dut.cr_n[p] == 0));
  end

  // cleared: what the module holds after a cycle with `on` low
  wire empty = !m_awvalid && f_n == 0 && !dut.g_v && !dut.s_v && !m_wvalid && n_aw == 0;
  wire norm = started && (p_on || empty);      // the registers that `clear` resets agree with the bus
  logic [3:0] firsts;
  always_comb begin
    firsts = 4'(dut.g_v && dut.g_first) + 4'(dut.es == 2'd2 && dut.e_first);
    for (int i = 0; i < 8; i++) if (4'(i) < f_n) firsts = firsts + 4'(dut.ff[dut.fr[2:0] + 3'(i)][FB]);
  end
  always_comb if (started) begin
    if (!p_on) begin
      i_clear: assert (dut.dw == 0 && dut.dr == 0 && dut.mw == 0 && dut.mr == 0 && dut.hr == 0 && dut.w == 0 && dut.w0 == 0 && dut.r == 0
                       && dut.ps == 0 && !dut.z1_v && !dut.z2_v && !dut.z3_v && !dut.y1_v && !dut.y2_v && !dut.y3_end && !dut.i_v && !dut.c0_v
                       && dut.es == 0 && dut.to_ring == 0 && dut.again == 0 && !dut.midway && !dut.discard && !dut.tx_pronto && !dut.idle);
      if (p_quiet) i_empty: assert (empty);
    end
    if (norm) i_firsts: assert (4'(3'(dut.mr - dut.hr)) == firsts);
  end

  // what the outside sees
  always_comb if (started) begin
    a_aw_stable: assert (!was_aw || (m_awvalid && m_awaddr == was_awaddr && m_awlen == was_awlen));
    a_aw_limit: assert (!raise || n_out < 7'd32);
    if (m_wvalid) begin a_w_after: assert (q_n != 0 || raise); a_w_last: assert (m_wlast == (beat == cur.len)); a_w_strb: assert (m_wstrb == (cur.bell ? 64'hFF << {me, 3'd0} : '1)); end
    if (quiet) a_quiet: assert (!m_awvalid && !m_wvalid && n_out == 0 && !on);
  end
  always_comb if (started && raise) begin
    a_aw_on: assert (p_on);
    a_aw_known: assert (m_awaddr[63:26] == high && is_active(a_p));
    if (a_bell) a_aw_bell: assert (m_awaddr == (bell[a_p] | {58'd0, me, 3'd0}) && m_awlen == 0);
    else begin
      a_aw_ring: assert (m_awaddr[5:0] == 0 && a_after <= ring_size);
      a_aw_4k: assert (7'(a_i[5:0]) + 7'(m_awlen[5:0]) + 7'd1 <= 7'd64 && m_awlen < 8'd64);
    end
  end
  logic was_w, was_wlast; logic [511:0] was_wdata; logic [63:0] was_wstrb;
  always_ff @(posedge clk) begin was_w <= !rst && m_wvalid && !m_wready; was_wdata <= m_wdata; was_wstrb <= m_wstrb; was_wlast <= m_wlast; end
  always_comb if (started && was_w) a_w_stable: assert (m_wvalid && m_wdata == was_wdata && m_wstrb == was_wstrb && m_wlast == was_wlast);
  always_comb if (started && p_quiet && !on && !p_on) a_quiet_stays: assert (quiet);
endmodule
