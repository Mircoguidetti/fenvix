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
    if (started) assume (me == me_q && ring_a == ring_q && wp == wp_q && session == ses_q && active == act_q && high == high_q);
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
  typedef struct packed { logic bell; logic [3:0] p; logic [7:0] len; logic [23:0] pos; logic first; logic [8:0] rest; logic [47:0] c; logic [23:0] prev; logic [1:0] tag; } burst_t;
  logic [23:0] aw_pos;
  wire [23:0] aw_pos_n = a_ours && !a_bell ? aw_pos + 24'(m_awlen) + 24'd1 : aw_pos;
  // `first` and `rest` (lines of the same message still without an address) are taken from the module when the address appears
  wire [3:0] last_f = dut.fw - 4'd1;
  localparam int FC = 48, FW = FC + BB, FB = FW + 7;           // fields of dut.ff: content, line, beats, first, bell
  wire [FB+1:0] last_ff = dut.ff[last_f[2:0]];
  logic [23:0] hd_last;                        // wp: the head in the last bell whose address has appeared
  logic [1:0] iss_tag;                         // of the last burst given to the queue: before (0), in (1), after (2) the message that is followed, group 4
  burst_t q_in;
  always_comb begin q_in.bell = a_bell; q_in.p = a_p; q_in.len = m_awlen; q_in.pos = aw_pos; q_in.first = last_ff[FB]; q_in.c = last_ff[47:0]; q_in.prev = hd_last; q_in.tag = iss_tag; q_in.rest = dut.es == 2'd2 && !dut.e_first ? dut.e_rest : 9'd0; end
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
    if (rst || quiet) hd_last <= '0; else if (a_ours && a_bell) hd_last <= q_in.c[47:24];
    if (rst || quiet) aw_pos <= '0; else aw_pos <= aw_pos_n;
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
    if (dut.g_v) i_g: assert (dut.g_rest != 0 && 9'(b_g) + 9'(dut.g_rest) == 9'(F[x_g].len) + 9'd1 && dut.g_bell == F[x_g].bell && dut.g_first == (F[x_g].first && b_g == 0) && dut.g_c == F[x_g].c);
    else i_gn: assert (b_g == 0);
  end
  for (genvar i = 0; i < 8; i++) begin : f
    wire [2:0] a = dut.fr[2:0] + 3'(i);
    wire [FB+1:0] e = dut.ff[a];
    always_comb if (started && 4'(i) < f_n) begin
      i_ff: assert (8'(e[FW +: 7]) == F[x_f + 5'(i)].len + 8'd1 && e[FW +: 7] != 0 && e[FW +: 7] <= 7'd64 && e[FB+1] == F[x_f + 5'(i)].bell && e[FB] == F[x_f + 5'(i)].first && e[47:0] == F[x_f + 5'(i)].c);
    end
  end
  for (genvar j = 0; j < 12; j++) begin : l
    always_comb if (started && 5'(j) < q_n + 5'(raise)) begin
      i_bell1: assert (F[j].len <= 8'd63 && 10'(F[j].len) + 10'd1 + 10'(F[j].rest) <= 10'd256 && (!F[j].bell || (F[j].len == 0 && !F[j].first && F[j].rest == 0)));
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
  wire norm = started && (p_on || p_quiet);    // the registers that `clear` resets agree with the bus
  logic [3:0] firsts;
  always_comb begin
    firsts = 4'(dut.g_v && dut.g_first) + 4'(dut.es == 2'd2 && dut.e_first);
    for (int i = 0; i < 8; i++) if (4'(i) < f_n) firsts = firsts + 4'(dut.ff[dut.fr[2:0] + 3'(i)][FB]);
  end
  always_comb if (started) begin
    if (!p_on) begin
      i_clear: assert (dut.dw == 0 && dut.dr == 0 && dut.mw == 0 && dut.mr == 0 && dut.hr == 0 && dut.w == 0 && dut.w0 == 0 && dut.r == 0
                       && dut.ps == 0 && !dut.z1_v && !dut.z2_v && !dut.z3_v && !dut.y1_v && !dut.y2_v && !dut.y3_end && !dut.i_v && !dut.c0_v
                       && dut.es == 0 && dut.to_ring == 0 && dut.again == 0 && !dut.midway && !dut.discard && !dut.tx_pronto && !dut.idle
                       && dut.tail[wp] == 0 && dut.tail_told[wp] == 0 && dut.head_told[wp] == 0);
      if (p_quiet) i_empty: assert (empty);
    end
    if (norm) i_firsts: assert (4'(3'(dut.mr - dut.hr)) == firsts);
  end

  // what the outside sees
  always_comb if (started) begin
    a_aw_stable: assert (!was_aw || (m_awvalid && m_awaddr == was_awaddr && m_awlen == was_awlen));
    if (!on) a_cr_off: assert (!cr_pronto);
    if (started && !p_on) a_cleared: assert (!tx_pronto && !self_v);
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
  // ================================================================ ports: what the reader finds
  wire ours = wb && cur.p == wp;               // `cur.p` comes from the address
  wire [511:0] D = m_wdata;
  wire [63:0] D8 = m_wdata[{me, 6'd0} +: 64];
  logic [23:0] pos, told_tail, told_head, hf_seen, p_from; wire [23:0] hf_now = p_on ? head_from[wp] : hf_seen;
  logic in_msg; logic [7:0] h_n, h_i;          // of the message on the bus, whoever it is for
  always_ff @(posedge clk) begin
    hf_seen <= rst || quiet ? 24'd0 : hf_now; p_from <= head_from[wp];
    if (rst || quiet) begin pos <= '0; told_tail <= '0; told_head <= '0; in_msg <= 1'b0; end
    else if (wb) begin
      if (cur.bell) begin if (cur.p == wp) begin told_tail <= D8[23:0]; told_head <= D8[47:24]; end end
      else begin
        if (cur.p == wp) pos <= pos + 24'd1;
        if (!in_msg) begin in_msg <= D[135:128] != 0; h_n <= D[135:128]; h_i <= '0; end
        else begin h_i <= h_i + 8'd1; if (h_i + 8'd1 == h_n) in_msg <= 1'b0; end
      end
    end
  end
  // the reader goes on up to what has been written. What I have read of its ring moves on by at most what fits beyond the last head I gave:
  // the peer never writes further (it only knows the heads already on the bus, which are not newer)
  logic [23:0] p_to;
  always_ff @(posedge clk) p_to <= head_to[wp];
  always_comb begin
    if (!p_on) assume (head_to[wp] == 0 && head_from[wp] == 0);
    else begin
      assume (head_to[wp] - p_to <= pos - p_to);
      if (head_from[wp] != p_from) assume (head_from[wp] - p_from <= ring_size && head_from[wp] - hd_last <= ring_size);
    end
  end

  // ================================================================ group 3: positions of `wp`, message by message, from the ring back to `tail`
  wire [4:0] N = q_n + 5'(raise);
  wire [23:0] np [0:12], hh [0:12];
  assign np[12] = aw_pos_n, hh[12] = a_ours && a_bell ? q_in.c[47:24] : hd_last;
  for (genvar j = 0; j < 12; j++) begin : ch
    wire here = 5'(j) < N && F[j].p == wp;
    assign np[j] = here ? F[j].pos : np[j+1];
    assign hh[j] = here && F[j].bell ? F[j].prev : hh[j+1];
    always_comb if (started && here) begin
      i_np: assert (F[j].pos + (F[j].bell ? 24'd0 : 24'(F[j].len) + 24'd1) == np[j+1]);
      if (F[j].bell) i_btail: assert (F[j].c[23:0] == F[j].pos);
      if (F[j].bell) i_hh: assert (F[j].c[47:24] == hh[j+1] && F[j].c[47:24] - F[j].prev <= ring_size);
    end
    // the bursts of one message follow each other; nothing gets in between
    always_comb if (started && 5'(j) + 5'd1 < N) begin
      i_rest: assert (F[j].rest == (F[j+1].bell || F[j+1].first ? 9'd0 : 9'(F[j+1].len) + 9'd1 + F[j+1].rest));
    end
  end
  function automatic logic hdr_ok(input logic [511:0] h, input logic [3:0] p, input logic [23:0] at, input logic [8:0] lines);
    hdr_ok = h[15:0] == 16'h5846 && h[31:16] == session && (p != wp || h[55:32] == at) && h[63:56] == {5'd0, me} && {1'b0, h[135:128]} + 9'd1 == lines
             && h[143:136] <= 8'd16 && h[159:144] == 0 && h[255:192] == 0; endfunction
  function automatic logic msg_hdr(input logic [511:0] h, input logic [BM-1:0] m); msg_hdr = hdr_ok(h, m[BB+33 +: 4], m[BB+9 +: 24], m[BB +: 9]); endfunction
  // the chain of the messages of wp not yet at the addresses: z1 is the newest
  function automatic logic is_wp(input logic v, input logic [BM-1:0] m); is_wp = v && m[BB+33 +: 4] == wp; endfunction
  wire [23:0] c1 = is_wp(dut.z1_v, dut.z1_m) ? dut.z1_m[BB+9 +: 24] : dut.tail[wp];
  wire [23:0] c2 = is_wp(dut.z2_v, dut.z2_m) ? dut.z2_m[BB+9 +: 24] : c1;
  wire [23:0] c3 = is_wp(dut.z3_v, dut.z3_m) ? dut.z3_m[BB+9 +: 24] : c2;
  wire [23:0] cm [0:4];
  assign cm[4] = c3;
  for (genvar i = 0; i < 4; i++) begin : mq
    wire [1:0] a = dut.mr[1:0] + 2'(i);
    wire here = is_wp(3'(i) < m_todo, dut.mf[a]);
    assign cm[i] = here ? dut.mf[a][BB+9 +: 24] : cm[i+1];
    always_comb if (norm) begin
      if (here) i_cm: assert (dut.mf[a][BB+9 +: 24] + 24'(dut.mf[a][BB +: 9]) == cm[i+1]);
      if (3'(i) < m_todo) i_hf: assert (msg_hdr(dut.hf[a], dut.mf[a]));
    end
  end
  wire e_msg = dut.es == 2'd2;
  wire [23:0] ce = e_msg && dut.e_p == wp ? dut.e_pos : cm[0];
  // headers: the k-th still to be read sits in the slot hr + k
  wire [3:0] ahead [0:8];
  assign ahead[0] = 4'(dut.g_v && dut.g_first);
  for (genvar i = 0; i < 8; i++) begin : fh
    wire [2:0] a = dut.fr[2:0] + 3'(i);
    wire here = 4'(i) < f_n && dut.ff[a][FB];
    assign ahead[i+1] = ahead[i] + 4'(here);
    always_comb if (started && here) begin
      if (norm) i_slot: assert (dut.ff[a][1:0] == dut.hr[1:0] + ahead[i][1:0]);
      i_fhdr: assert (hdr_ok(dut.hf[dut.ff[a][1:0]], F[x_f + 5'(i)].p, F[x_f + 5'(i)].pos, 9'(F[x_f + 5'(i)].len) + 9'd1 + F[x_f + 5'(i)].rest));
    end
  end
  wire [8:0] to_come = e_msg && !dut.e_first ? dut.e_rest : 9'd0;
  wire [7:0] h_left = in_msg ? h_n - h_i : 8'd0;
  always_comb if (started) begin
    i_pos: assert (pos == np[0] + (N != 0 && F[0].p == wp && !F[0].bell ? 24'(beat) : 24'd0));
    if (dut.z1_v) i_h1: assert (msg_hdr(dut.z1_h, dut.z1_m));
    if (dut.z2_v) i_h2: assert (msg_hdr(dut.z2_h, dut.z2_m));
    if (dut.z3_v) i_h3: assert (msg_hdr(dut.z3_h, dut.z3_m));
    if (dut.g_v && dut.g_first) i_ghdr: assert ((!norm || dut.g_c[1:0] == dut.hr[1:0]) && hdr_ok(dut.hf[dut.g_c[1:0]], F[x_g].p, F[x_g].pos, 9'(F[x_g].len) + 9'd1 + F[x_g].rest));
    if (dut.s_v && dut.s_first) i_shdr: assert (hdr_ok(dut.s_h, F[x_s].p, F[x_s].pos, 9'(F[x_s].len) + 9'd1 + F[x_s].rest));
    if (dut.s_v && dut.s_bell) i_sbell: assert (dut.s_h == {8{session, F[x_s].c}});
    if (m_wvalid && F[0].first && beat == 0) i_whdr: assert (hdr_ok(D, F[0].p, F[0].pos, 9'(F[0].len) + 9'd1 + F[0].rest));
    if (m_wvalid && F[0].bell) i_wbell2: assert (D == {8{session, F[0].c}});
    i_h: assert (!in_msg || h_i < h_n);
    i_heads: assert (told_head == hh[0]);
    if (norm) i_last: assert (dut.head_told[wp] == hh[12] && hf_now - hh[12] <= ring_size);
    if (!p_on && p_quiet) i_zero: assert (aw_pos == 0 && pos == 0 && told_tail == 0 && told_head == 0 && hf_seen == 0 && hd_last == 0 && !in_msg);
    // lines still missing to the message on the bus
    if (N == 0) begin if (norm) i_left0: assert (9'(h_left) == to_come); end
    else i_left: assert (9'(h_left) == (F[0].bell || (F[0].first && beat == 0) ? 9'd0 : 9'(F[0].len) + 9'd1 - 9'(beat) + F[0].rest));
    if (norm && N != 0) i_lastrest: assert (F[N-1].rest == to_come);
    if (norm) begin
      if (dut.z1_v) i_c1: assert (!is_wp(1'b1, dut.z1_m) || c1 + 24'(dut.z1_m[BB +: 9]) == dut.tail[wp]);
      if (dut.z2_v) i_c2: assert (!is_wp(1'b1, dut.z2_m) || c2 + 24'(dut.z2_m[BB +: 9]) == c1);
      if (dut.z3_v) i_c3: assert (!is_wp(1'b1, dut.z3_m) || c3 + 24'(dut.z3_m[BB +: 9]) == c2);
      if (e_msg && dut.e_p == wp) i_ce: assert (dut.e_pos + 24'(dut.e_rest) == cm[0]);
      i_aw: assert (aw_pos_n == ce);
      if (!(e_msg && dut.e_p == wp && !dut.e_first)) i_told: assert (dut.tail_told[wp] == aw_pos_n);
      if (e_msg && dut.e_first) i_eh: assert (dut.e_h == dut.mr[1:0] - 2'd1 && hdr_ok(dut.hf[dut.e_h], dut.e_p, dut.e_pos, dut.e_rest));
      // room: never more than one ring between what was read and what has been given away
      i_tail: assert (dut.tail[wp] - head_to[wp] <= ring_size && pos - head_to[wp] <= dut.tail[wp] - head_to[wp] && aw_pos_n - head_to[wp] <= dut.tail[wp] - head_to[wp]);
      if (dut.ps[1] && dut.t_p == wp) i_used: assert (dut.tail[wp] - head_to[wp] <= dut.t_used && dut.t_used <= ring_size);
      if (dut.ps == 2'd3 && dut.t_p == wp) i_fits: assert (dut.t_used + 24'(dut.t_lines) <= ring_size);
    end
  end
  // what the receiver of this FPGA takes for granted about `tail_to` (its harness, recv_ind.sv, assumes exactly this)
  logic [23:0] p_tail; always_ff @(posedge clk) p_tail <= tail_to[wp];
  always_comb if (started && p_on) begin
    a_tail_step: assert (tail_to[wp] - p_tail <= 24'd256);
    a_tail_room: assert (tail_to[wp] - head_to[wp] <= ring_size);
  end
  always_comb if (started) begin
    if (a_ours && a_bell) a_head_true: assert (hf_now - q_in.c[47:24] <= ring_size);     // never beyond what has been read
    if (a_ours && !a_bell) begin
      a_aw_place: assert (24'(a_i) == (aw_pos & (ring_size - 24'd1)));
      a_aw_room: assert (aw_pos + 24'(m_awlen) + 24'd1 - head_to[wp] <= ring_size || !p_on);
    end
    if (ours && cur.bell) begin
      a_bell_tail: assert (D8[23:0] == pos && !in_msg);
      a_bell_head: assert (D8[47:24] - told_head <= ring_size);                // never backwards
      a_bell_session: assert (D8[63:48] == session);
    end
    if (ours && !cur.bell && !in_msg) begin
      a_h_fixed: assert (D[15:0] == 16'h5846 && D[31:16] == session && D[55:32] == pos && D[63:56] == {5'd0, me});
      a_h_zero: assert (D[159:144] == 0 && D[255:192] == 0 && D[143:136] <= 8'd16);
    end
  end
  // ================================================================ group 4: the lots of the machine, as the contract reads them
  function automatic logic [3:0] who(input logic [7:0] a); who = a == 8'd255 ? 4'd8 : a < 8'd8 ? a[3:0] : 4'd9; endfunction
  logic mid, bad; logic [7:0] l_a, l_next; logic [15:0] l_lot, l_run; logic [31:0] l_k;
  wire known = is_active(who(tx_a));
  wire right = tx_riga != 8'd255 && (mid ? tx_riga == l_next && tx_a == l_a && tx_lotto == l_lot && tx_corsa == l_run && tx_k == l_k : tx_riga == 8'd0);
  wire dropping = mid && bad;                  // a line was wrong: the rest of the lot goes too
  logic x_v, x_good, x_self, x_elot, x_eoff, x2_elot, x2_eoff, x_ecr;
  always_ff @(posedge clk) begin
    x_v <= tx && on; x_good <= !dropping && right && !tx_self && known; x_self <= tx && on && !dropping && right && tx_self;
    x_elot <= tx && on && !dropping && !right; x_eoff <= tx && on && !dropping && right && !tx_self && !known;
    x_ecr <= on && cr && !is_active(who(cr_a)); x2_elot <= x_elot; x2_eoff <= x_eoff || x_ecr;
    if (!on) begin mid <= 1'b0; bad <= 1'b0; end
    else if (tx) begin
      mid <= !tx_ultima; bad <= !tx_ultima && (dropping || !right || !(known || tx_self)); l_next <= tx_riga + 8'd1;
      if (!mid) begin l_a <= tx_a; l_lot <= tx_lotto; l_run <= tx_corsa; l_k <= tx_k; end
    end
  end
  wire fresh = dut.i_v && !dut.midway;
  always_comb if (started) begin
    i_iv: assert (dut.i_v == x_v);
    i_spec: assert (mid == (dut.i_v ? !dut.i_last : dut.midway) && bad == (dut.i_v ? !dut.i_last && (dut.discard || !dut.i_right || !dut.i_known) : dut.discard)
                    && (!dut.discard || dut.midway));
    if (mid) i_spec2: assert (l_next == (dut.i_v ? dut.i_line + 8'd1 : dut.l_line)
                              && {l_a, l_lot, l_run, l_k} == (fresh ? {dut.i_a, dut.i_lot, dut.i_run, dut.i_k} : {dut.l_a, dut.l_lot, dut.l_run, dut.l_k}));
    if (dut.i_v) a_accept: assert (dut.i_good == x_good);        // taken into the buffer exactly when the contract says so
    i_x: assert (x_elot == (dut.i_v && !dut.discard && !dut.i_right) && x_eoff == (dut.i_v && !dut.discard && dut.i_right && !dut.i_known) && x_ecr == (dut.c0_v && !dut.c0_known) && (!dut.c0_v || dut.c0_p <= 4'd9));
    a_self: assert (self_v == x_self);
    a_e_lot: assert (e_lot == (x2_elot && p_on) || !on);
    a_e_off: assert (e_off == (x2_eoff && p_on) || !on);
  end
  logic [592:0] x_l;
  always_ff @(posedge clk) x_l <= {tx_lotto, tx_corsa, tx_k, tx_riga, tx_ultima, tx_d, 8'd0};
  always_comb if (started && self_v) a_self_d: assert ({self_lot, self_run, self_k, self_line, self_last, self_d, 8'd0} == x_l);

  // ---------------------------------------------------------------- lines waiting, record by record. R: lines read from the buffer; w0: end of the last whole lot
  logic [BB:0] R, lo;                          // since the turn-on: lines read from the buffer, lines on the bus
  wire w_data = m_wvalid && !F[0].bell && !(F[0].first && beat == 0), s_data = dut.s_v && !dut.s_bell && !dut.s_first;
  always_ff @(posedge clk) begin
    R <= rst || quiet ? '0 : R + (BB+1)'(dut.buf_en); lo <= rst || quiet ? '0 : lo + (BB+1)'(w_data && m_wready);
  end
  wire [8:0] n_g = dut.g_v && !dut.g_bell ? 9'(dut.g_rest) - 9'(dut.g_first) : 9'd0;
  wire [8:0] n_e = e_msg ? dut.e_rest - 9'(dut.e_first) : 9'd0;
  wire [8:0] n_f [0:7], n_m [0:3], n_l [0:63];
  wire [1:0] t_f [0:7];
  for (genvar i = 0; i < 8; i++) begin : nf
    wire [2:0] a = dut.fr[2:0] + 3'(i);
    assign n_f[i] = 4'(i) < f_n && !dut.ff[a][FB+1] ? 9'(dut.ff[a][FW +: 7]) - 9'(dut.ff[a][FB]) : 9'd0;
    assign t_f[i] = 4'(i) < f_n ? F[x_f + 5'(i)].tag : 2'd3;
  end
  for (genvar i = 0; i < 4; i++) begin : nm
    wire [1:0] a = dut.mr[1:0] + 2'(i);
    assign n_m[i] = 3'(i) < m_todo ? dut.mf[a][BB +: 9] - 9'd1 : 9'd0;
  end
  for (genvar i = 0; i < 64; i++) begin : nl
    wire [5:0] a = 6'(i) - dut.dr[5:0];
    assign n_l[i] = 7'(a) < lots ? 9'(dut.lf[i][32+BB +: 8]) : 9'd0;
  end
  wire [8:0] n_z1 = dut.z1_v ? dut.z1_m[BB +: 9] - 9'd1 : 9'd0, n_z2 = dut.z2_v ? dut.z2_m[BB +: 9] - 9'd1 : 9'd0, n_z3 = dut.z3_v ? dut.z3_m[BB +: 9] - 9'd1 : 9'd0;
  wire [8:0] n_y1 = dut.y1_end ? 9'(dut.y1_l[BB +: 8]) : 9'd0, n_y2 = dut.y2_end ? 9'(dut.y2_l[BB +: 8]) : 9'd0, n_y3 = dut.y3_end ? 9'(dut.y3_l[BB +: 8]) : 9'd0;
  wire [BB:0] left_all = dut.w0 - R;
  // What waits, from the oldest to the newest: g, the 8 of ff, e, the 4 of mf, z3, z2, z1, the 64 of lf, y3, y2, y1. No sum over them (the solvers do not get
  // through 80 terms): every item carries the place of its first line, and three local facts say the same thing.
  //   front:  the oldest item starts at R;      link: an item ends where the next one starts (the last one at w0);      inside: it lies between R and w0
  // `p_x`: where the first line not older than the stage x is. Places are modulo the buffer; `inside` says that nothing goes round.
  localparam logic [BB:0] MOST = (BB+1)'((1 << BB) - 2);
  wire [BB-1:0] p_y1 = n_y1 != 0 ? dut.y1_l[BB-1:0] : dut.w0[BB-1:0], p_y2 = n_y2 != 0 ? dut.y2_l[BB-1:0] : p_y1, p_y3 = n_y3 != 0 ? dut.y3_l[BB-1:0] : p_y2;
  wire [BB-1:0] p_l = lots != 0 ? dut.lf[dut.dr[5:0]][32 +: BB] : p_y3;
  wire [BB-1:0] p_z1 = n_z1 != 0 ? dut.z1_m[BB-1:0] : p_l, p_z2 = n_z2 != 0 ? dut.z2_m[BB-1:0] : p_z1, p_z3 = n_z3 != 0 ? dut.z3_m[BB-1:0] : p_z2;
  wire [BB-1:0] s_m [0:3], p_m [0:4], s_f [0:7], p_f [0:8];
  assign p_m[4] = p_z3;
  for (genvar i = 0; i < 4; i++) begin : pm
    wire [1:0] a = dut.mr[1:0] + 2'(i);
    assign s_m[i] = dut.mf[a][BB-1:0], p_m[i] = n_m[i] != 0 ? s_m[i] : p_m[i+1];
  end
  wire [BB-1:0] p_e = n_e != 0 ? dut.e_w : p_m[0];
  assign p_f[8] = p_e;
  for (genvar i = 0; i < 8; i++) begin : pf
    wire [2:0] a = dut.fr[2:0] + 3'(i);
    assign s_f[i] = dut.ff[a][FC +: BB], p_f[i] = n_f[i] != 0 ? s_f[i] : p_f[i+1];
  end
  wire [BB-1:0] p_g = n_g != 0 ? dut.g_w : p_f[0];
  logic [8:0] f_later;                         // some lines of ff after this place: they stay in order also when the machine is turned off
  always_comb begin f_later[8] = 1'b0; for (int i = 7; i >= 0; i--) f_later[i] = f_later[i+1] || n_f[i] != 0; end
  function automatic logic link(input logic [BB-1:0] a, input logic [8:0] n, input logic [BB-1:0] next); link = n == 0 || a + BB'(n) == next; endfunction
  function automatic logic inside_(input logic [BB-1:0] a, input logic [8:0] n, input logic [BB:0] room);
    logic [BB-1:0] o; o = a - R[BB-1:0]; inside_ = n == 0 || (BB+1)'(o) + (BB+1)'(n) <= room; endfunction
  wire [BB:0] room = norm ? left_all : MOST;
  function automatic logic far(input logic [BB-1:0] a); far = n_g == 0 || a != R[BB-1:0]; endfunction          // not the next line to be read, while g has some
  always_comb if (started) begin
    i_R: assert (R == lo + (BB+1)'(w_data) + (BB+1)'(s_data));
    if (norm) begin
      i_r: assert (dut.r == R);
      i_front: assert (p_g == R[BB-1:0]);
      i_link_y1: assert (link(dut.y1_l[BB-1:0], n_y1, dut.w0[BB-1:0])); i_in_y1: assert (inside_(dut.y1_l[BB-1:0], n_y1, left_all));
      i_link_y2: assert (link(dut.y2_l[BB-1:0], n_y2, p_y1)); i_in_y2: assert (inside_(dut.y2_l[BB-1:0], n_y2, left_all));
      i_link_y3: assert (link(dut.y3_l[BB-1:0], n_y3, p_y2)); i_in_y3: assert (inside_(dut.y3_l[BB-1:0], n_y3, left_all));
      i_link_z1: assert (link(dut.z1_m[BB-1:0], n_z1, p_l)); i_in_z1: assert (inside_(dut.z1_m[BB-1:0], n_z1, left_all));
      i_link_z2: assert (link(dut.z2_m[BB-1:0], n_z2, p_z1)); i_in_z2: assert (inside_(dut.z2_m[BB-1:0], n_z2, left_all));
      i_link_z3: assert (link(dut.z3_m[BB-1:0], n_z3, p_z2)); i_in_z3: assert (inside_(dut.z3_m[BB-1:0], n_z3, left_all));
      i_link_e: assert (link(dut.e_w, n_e, p_m[0])); i_in_e: assert (inside_(dut.e_w, n_e, left_all));
      i_wpos: assert (dut.w - dut.w0 == (dut.midway && !dut.discard && dut.l_a != {5'd0, me} ? (BB+1)'(dut.l_line) : '0));     // a lot for myself takes no place
      i_fullw: assert (dut.w - R <= (BB+1)'(1 << BB));
      i_full: assert ((!dut.tx_pronto || dut.w - R <= (BB+1)'((1 << BB) - 4)) && dut.w - R + (BB+1)'(dut.i_v) <= (BB+1)'((1 << BB) - 2) && left_all <= dut.w - R);
    end
    if (!p_on && p_quiet) i_zero2: assert (R == 0 && lo == 0);
    if (n_g != 0 || f_later[0]) i_front_f: assert (p_g == R[BB-1:0]);
    if (norm || f_later[0]) i_link_g: assert (link(dut.g_w, n_g, p_f[0]));
    i_in_g: assert (inside_(dut.g_w, n_g, room));
    // stepping stones: what comes after the stages g..f, e..m, z is not at the front while g has lines (they follow from link and inside, in the same state)
    if (norm) begin i_far_e: assert (far(p_e)); i_far_z: assert (far(p_z3)); i_far_l: assert (far(p_l)); i_far_y: assert (far(p_y3)); end
  end
  for (genvar i = 0; i < 4; i++) begin : cm_p
    always_comb if (started && norm) begin i_link_m: assert (link(s_m[i], n_m[i], p_m[i+1])); i_in_m: assert (inside_(s_m[i], n_m[i], left_all)); if (n_m[i] != 0) i_far_m: assert (far(s_m[i])); end
  end
  for (genvar i = 0; i < 8; i++) begin : cf_p
    always_comb if (started) begin
      if (norm || f_later[i+1]) i_link_f: assert (link(s_f[i], n_f[i], p_f[i+1]));
      i_in_f: assert (inside_(s_f[i], n_f[i], room));
      if (n_f[i] != 0) i_far_f: assert (far(s_f[i]));
    end
  end
  for (genvar i = 0; i < 64; i++) begin : cl_p
    wire [5:0] a = 6'(i) - dut.dr[5:0];
    wire [BB-1:0] st = dut.lf[i][32 +: BB];
    always_comb if (started && norm) begin
      i_link_l: assert (link(st, n_l[i], 7'(a) + 7'd1 == lots ? p_y3 : dut.lf[(i + 1) % 64][32 +: BB]));
      i_in_l: assert (inside_(st, n_l[i], left_all));
      if (n_l[i] != 0) i_far_c: assert (far(st));
    end
  end

  // ================================================================ group 5: one line, or one credit, followed from the machine to the bus
  // `kind` 0: a line of a lot (any lot, any line, any participant); 1: a credit for wp. It is picked once, at any time.
  typedef enum logic [3:0] {NONE, CUR, Y1, Y2, Y3, LF, C0, CM, Z1, Z2, Z3, MF, E, BUS, DONE} loc_t;
  loc_t loc; logic kind;
  logic [511:0] td; logic [15:0] t_lot, t_run, cv; logic [31:0] t_k, t_s; logic [3:0] t_p; logic [7:0] t_i, tn; logic t_last;
  logic [BB:0] ts; logic [5:0] tl; logic [1:0] tm; logic [3:0] ci; logic [4:0] tc; logic [8:0] mr_c;
  logic [31:0] f1, f2, f3; logic fv1, fv2, fv3; logic [511:0] d1, d2;
  wire issue = dut.issue_ok && !dut.clear && (dut.es == 2'd1 || dut.es == 2'd2);
  wire tl_front = dut.dr[5:0] == tl;
  logic p_tag1; logic [15:0] h_lot, h_run; logic [31:0] h_k;
  wire hdr_beat = wb && !cur.bell && !in_msg;
  wire over = hdr_beat ? cur.tag == 2'd1 && D[135:128] == 0 : wb && !cur.bell && p_tag1 && h_i + 8'd1 == h_n;
  function automatic logic [31:0] crc_line(input logic [511:0] d); crc_line = dut.crc_join(dut.crc_pieces(d)); endfunction
  always_ff @(posedge clk) begin
    if (hdr_beat) begin p_tag1 <= cur.tag == 2'd1; h_lot <= D[79:64]; h_run <= D[95:80]; h_k <= D[127:96]; end
    if (issue) iss_tag <= loc == E ? 2'd1 : loc == BUS || loc == DONE ? 2'd2 : 2'd0;
    if (dut.buf_en && F[x_g].tag == 2'd1) mr_c <= mr_c + 9'd1;
    f2 <= f1; f3 <= f2; fv2 <= fv1; fv3 <= fv2; d1 <= dut.i_d; d2 <= d1;
    if (dut.i_good) begin f1 <= dut.crc_advance(dut.midway ? f1 : 32'hFFFF_FFFF) ^ crc_line(dut.i_d); fv1 <= 1'b1; end
    if (rst || !p_on) begin fv1 <= 1'b0; fv2 <= 1'b0; fv3 <= 1'b0; end
    if (rst) begin loc <= NONE; kind <= pick; p_tag1 <= 1'b0; iss_tag <= '0; mr_c <= '0; end
    else begin
      case (loc)
        NONE: if (!on) begin end else if (!kind && dut.i_good && pick) begin
            loc <= dut.i_last ? Y1 : CUR; td <= dut.i_d; t_p <= dut.i_p; t_lot <= dut.i_lot; t_run <= dut.i_run; t_k <= dut.i_k; t_i <= dut.i_line;
            t_last <= dut.i_last; tn <= dut.i_line + 8'd1; ts <= dut.w0;
          end else if (kind && cr && who(cr_a) == wp && pick) begin loc <= C0; cv <= cr_lotto; t_p <= wp; end
        CUR: if (dut.i_v) begin tn <= dut.i_line + 8'd1; if (!dut.i_good) loc <= NONE; else if (dut.i_last) loc <= Y1; end
        Y1: begin loc <= Y2; t_s <= f1; end
        Y2: loc <= Y3;
        Y3: begin loc <= LF; tl <= dut.dw[5:0]; end
        LF: if (dut.take && dut.t_data && tl_front) begin loc <= Z1; tc <= dut.cr_n[t_p]; end
        C0: if (dut.c0_writes) begin loc <= CM; ci <= dut.cr_n[wp][3:0]; end
        CM: if (dut.take && dut.t_p == wp) begin loc <= Z1; tc <= dut.cr_n[t_p]; t_s <= dut.t_data ? dut.t_s : 32'hFFFF_FFFF; tn <= dut.t_data ? dut.t_n : 8'd0; end
        Z1: loc <= Z2;
        Z2: loc <= Z3;
        Z3: begin loc <= MF; tm <= dut.mw[1:0]; end
        MF: if (dut.es == 2'd0 && dut.bells_due == 0 && dut.mr[1:0] == tm) loc <= E;
        E: if (issue && dut.e_rest == 9'(dut.e_len)) loc <= over ? DONE : BUS;
        BUS: if (over) loc <= DONE;
        default: ;
      endcase
      // turned off: what has not reached the bus is lost (contract, rule 7)
      if (!on && loc != NONE && loc != BUS && loc != DONE) loc <= loc == E && !dut.e_first && !quiet ? BUS : DONE;
      if (quiet && loc == BUS) loc <= DONE;
    end
  end
  logic x_cr; always_ff @(posedge clk) x_cr <= cr && on;
  wire kl = !kind, tracked = loc != NONE && loc != DONE, on_bus = loc == E || loc == BUS;
  function automatic logic rec_ok(input logic [BL-1:0] l); rec_ok = l == {t_p, t_lot, t_run, t_k, tn, ts[BB-1:0]}; endfunction
  function automatic logic hok0(input logic [511:0] h);        // what the header must say
    hok0 = h[135:128] == tn && h[143:136] == 8'(tc) && (kind ? h[256 + 16*ci +: 16] == cv && h[143:136] > 8'(ci) : h[127:64] == {t_k, t_run, t_lot} && (5'(ci) < tc || h[256 + 16*ci +: 16] == 0)); endfunction
  function automatic logic hok(input logic [511:0] h);
    hok = hok0(h) && h[191:160] == ~(crc_line({h[511:192], 32'd0, h[159:0]}) ^ dut.crc_advance(t_s)); endfunction
  // `sent_h`: a copy of the header of the message followed, taken when it goes into its slot. Its CRC is worked out here, once; every slot, and what goes to the
  // bus, is then only compared with the copy
  logic [511:0] sent_h; always_ff @(posedge clk) if (loc == Z3) sent_h <= {dut.z3_h[511:192], dut.z3_c, dut.z3_h[159:0]};
  wire late = loc == MF || on_bus || loc == DONE;
  logic [3:0] mine_h; always_ff @(posedge clk) if (rst) mine_h <= '0; else if (dut.z3_v) mine_h[dut.mw[1:0]] <= loc == Z3;
  function automatic logic m_ok(input logic [BM-1:0] m); m_ok = m[BB+33 +: 4] == t_p && m[BB +: 9] == 9'(tn) + 9'd1 && (kind || m[BB-1:0] == ts[BB-1:0]); endfunction
  // the first burst of the message among those whose data have not started or are being read
  logic any; logic [8:0] U;
  always_comb begin
    any = 1'b0; U = loc == E ? n_e : on_bus ? 9'd0 : 9'(tn);
    for (int i = 7; i >= 0; i--) if (t_f[i] == 2'd1) begin any = 1'b1; U = n_f[i] + F[x_f + 5'(i)].rest; end
    if (dut.g_v && F[x_g].tag == 2'd1) begin any = 1'b1; U = n_g + F[x_g].rest; end
  end
  wire whole = tracked && kl && loc != CUR;    // the line belongs to a finished lot
  wire [BB:0] ta = ts + (BB+1)'(t_i), te = ts + (BB+1)'(tn);
  logic some;                                  // lines of it in the bursts given: turned off, a burst with only the header can be the last one, and its lines are never read
  always_comb begin some = dut.g_v && F[x_g].tag == 2'd1 && n_g != 0; for (int i = 0; i < 8; i++) if (t_f[i] == 2'd1 && n_f[i] != 0) some = 1'b1; end
  wire waits = !on_bus || U != 0;             // some of its lines are still to be read (after that, the lines of the next messages may already be read)
  wire wd1 = w_data && F[0].tag == 2'd1, sd1 = s_data && F[x_s].tag == 2'd1;
  always_comb if (started) begin
    i_loc: assert (loc <= DONE);
    if (loc == NONE || !on_bus && loc != DONE) i_mr0: assert (mr_c == 0 && !p_tag1);
    if (loc == CUR) i_cur: assert (dut.midway && !dut.discard && {t_p, t_lot, t_run, t_k} == {participant_of(dut.l_a), dut.l_lot, dut.l_run, dut.l_k} && ts == dut.w0 && t_i < dut.l_line && tn == dut.l_line && !t_last);
    if (tracked) i_norm: assert (norm && p_on || loc == BUS);
    if (whole) i_ti: assert (t_i < tn && t_last == (t_i + 8'd1 == tn) && is_active(t_p));
    if (kind && tracked) i_kp: assert (t_p == wp);
    if (loc == CUR || loc == Y1 || loc == Y2 || loc == Y3 || loc == LF) i_kline: assert (!kind);      // the places of a line, and those of a credit
    if (loc == C0 || loc == CM) i_kcred: assert (kind);
    if (loc == Y1) i_t_y1: assert (dut.y1_end && rec_ok(dut.y1_l) && fv1);
    if (loc == Y2) i_t_y2: assert (dut.y2_end && rec_ok(dut.y2_l) && fv2 && t_s == f2);
    if (loc == Y3) i_t_y3: assert (dut.y3_end && rec_ok(dut.y3_l) && dut.y3_s == t_s);
    if (loc == LF) i_t_lf: assert (7'(6'(tl - dut.dr[5:0])) < lots && rec_ok(dut.lf[tl][32 +: BL]) && dut.lf[tl][31:0] == t_s);
    if (loc == C0) i_t_c0: assert (kind && dut.c0_v && dut.c0_p == wp && dut.c0_l == cv);
    if (loc == CM) i_t_cm: assert (kind && 5'(ci) < dut.cr_n[wp]);
    if (loc == Z1) i_t_z1: assert (dut.z1_v && m_ok(dut.z1_m) && hok0(dut.z1_h) && dut.z1_s == t_s);
    if (dut.z1_v) i_z1c: assert (dut.z1_h[191:160] == 0);
    if (loc == Z2) i_t_z2: assert (dut.z2_v && m_ok(dut.z2_m) && hok0(dut.z2_h) && dut.z2_s == dut.crc_advance(t_s) && dut.z2_p == dut.crc_pieces(dut.z2_h) && dut.z2_h[191:160] == 0);
    if (loc == Z3) i_t_z3: assert (dut.z3_v && m_ok(dut.z3_m) && hok({dut.z3_h[511:192], dut.z3_c, dut.z3_h[159:0]}));
    if (loc == MF) i_t_mf: assert (3'(2'(tm - dut.mr[1:0])) < m_todo && m_ok(dut.mf[tm]) && mine_h[tm]);
    if (loc == MF || on_bus) i_sent: assert (hok(sent_h));
    if (loc == E) i_t_e: assert (e_msg && dut.e_p == t_p && (dut.e_first ? mine_h[dut.e_h] && dut.e_rest == 9'(tn) + 9'd1 && (kind || dut.e_w == ts[BB-1:0]) : dut.e_rest <= 9'(tn) && (kind || dut.e_w == te[BB-1:0] - BB'(dut.e_rest))));
    if (dut.g_v && F[x_g].tag == 2'd1) i_t_g: assert (!dut.g_bell && (!dut.g_first || mine_h[dut.g_c[1:0]]) && (kind || n_g == 0 || dut.g_w == te[BB-1:0] - F[x_g].rest[BB-1:0] - n_g[BB-1:0]));
    if (dut.s_v && dut.s_first && F[x_s].tag == 2'd1) i_t_s: assert (dut.s_h == sent_h);
    if (m_wvalid && F[0].first && beat == 0 && F[0].tag == 2'd1) i_t_w: assert (D == sent_h);
    if (in_msg && p_tag1) i_t_port: assert (on_bus && h_n == tn && (kind || {h_k, h_run, h_lot} == {t_k, t_run, t_lot}));
    if (dut.y1_v) i_y1s: assert (fv1 && dut.y1_p == dut.crc_pieces(d1) && f1 == (dut.crc_advance(dut.y1_first ? 32'hFFFF_FFFF : f2) ^ crc_line(d1)) && (dut.y1_first || fv2));
    else if (fv1 && p_on) i_y1h: assert (f1 == f2 && fv2);
    if (dut.y2_v) i_y2s: assert (fv2 && dut.y2_b == crc_line(d2) && f2 == (dut.crc_advance(dut.y2_first ? 32'hFFFF_FFFF : f3) ^ crc_line(d2)) && (dut.y2_first || fv3));
    else if (fv2 && p_on) i_y2h: assert (f2 == f3 && fv3);
    if (fv3) i_y3s: assert (dut.y3_s == f3);
    if (dut.midway && !dut.discard && dut.l_a != {5'd0, me}) i_fv: assert (fv1);
    if (dut.i_v) i_selfa: assert (dut.i_self == (dut.i_a == {5'd0, me}));
    if (whole && mr_c == 0 && !(dut.g_v && F[x_g].tag == 2'd1) && (norm || some)) begin          // before its first line is read: not at the front
      if (loc == Y1 || loc == Y2 || loc == Y3) i_ah_y: assert (far(ts[BB-1:0]));
      if (loc == LF) i_ah_l: assert (far(ts[BB-1:0]));
      if (loc == Z1 || loc == Z2 || loc == Z3) i_ah_z: assert (far(ts[BB-1:0]));
      if (loc == MF) i_ah_m: assert (far(ts[BB-1:0]));
      if (on_bus) i_ah_b: assert (far(ts[BB-1:0]));
    end
    if (whole && (norm || any)) begin
      if (waits && (norm || some)) i_where: assert (mr_c != 0 ? te - R == (BB+1)'(U) : te - R >= (BB+1)'(tn) && te - R <= MOST);     // its lines are the next to be read, once the first was
      if (on_bus) i_mrc: assert (mr_c + U == 9'(tn));
    end
    if (whole && norm && waits) i_before: assert ((BB+1)'(te - R) <= left_all);
    if (kl && tracked && (loc == CUR || mr_c <= 9'(t_i))) i_td: assert (dut.buf_m[ta[BB-1:0]] == td);
    if (sd1 && kl && mr_c == 9'(t_i) + 9'd1) i_td_q: assert (dut.buf_q == td);
    if (wd1 && kl && mr_c == 9'(t_i) + 9'd1 + 9'(sd1)) i_td_w: assert (D == td);
    if (on_bus) i_port_n: assert (mr_c == (in_msg && p_tag1 ? 9'(h_i) : 9'd0) + 9'(wd1) + 9'(sd1));
    if (wd1) i_wd1: assert (in_msg && p_tag1);
    if (sd1 && !w_data) i_sd1: assert (m_wvalid && F[0].tag == 2'd1 || in_msg && p_tag1);
  end
  function automatic logic [3:0] participant_of(input logic [7:0] a); participant_of = who(a); endfunction
  for (genvar g = 0; g < 16; g++) begin : cm_v
    always_comb if (started && loc == CM && ci == 4'(g)) i_t_cmv: assert (dut.g_cr[g].m[wp] == cv);
  end
  for (genvar i = 0; i < 8; i++) begin : tf
    wire [2:0] a = dut.fr[2:0] + 3'(i);
    wire [BB-1:0] w = dut.ff[a][FC +: BB];
    always_comb if (started && t_f[i] == 2'd1) i_t_f: assert (!dut.ff[a][FB+1] && (!dut.ff[a][FB] || mine_h[dut.ff[a][1:0]]) && (kind || n_f[i] == 0 || w == te[BB-1:0] - F[x_f + 5'(i)].rest[BB-1:0] - n_f[i][BB-1:0]));
  end
  for (genvar c = 0; c < 4; c++) begin : sl
    always_comb if (started && mine_h[c]) begin i_slot_h: assert (dut.hf[c] == sent_h); i_slot_l: assert (late); end
  end
  logic seen;                                  // the message is somewhere between its address and its last beat
  always_comb begin seen = in_msg && p_tag1; for (int j = 0; j < 12; j++) if (5'(j) < N && F[j].tag == 2'd1) seen = 1'b1; end
  // once the whole message has its addresses, the last burst given is its last one, or belongs to a later message
  always_comb if (started && norm && N != 0 && (loc == BUS || loc == DONE)) i_taglast: assert (F[N-1].tag == 2'd2 || (F[N-1].tag == 2'd1 && F[N-1].rest == 0));
  for (genvar j = 0; j < 12; j++) begin : tg
    always_comb if (started && 5'(j) < N) begin
      i_tag: assert ((on_bus || loc == DONE || F[j].tag == 0) && F[j].tag != 2'd3 && (loc != E || F[j].tag != 2'd2) && (loc != E || !dut.e_first || F[j].tag == 0));
      if (5'(j) + 5'd1 < N) i_tags: assert (F[j].tag <= F[j+1].tag && (F[j].tag != 2'd1 || F[j+1].tag != 2'd1 || !F[j+1].first) && (F[j].rest == 0 || F[j].tag == F[j+1].tag));
      if (F[j].tag == 2'd1) i_mine: assert (on_bus && !F[j].bell && F[j].p == t_p && 9'(F[j].len) + 9'(!F[j].first) + F[j].rest <= 9'(tn) && (!F[j].first || 9'(F[j].len) + F[j].rest == 9'(tn)));
    end
  end
  always_comb if (started) begin
    if (N != 0 && norm && loc == E && !dut.e_first) i_lasttag: assert (F[N-1].tag == 2'd1);
    if (norm && loc == BUS) i_seen: assert (seen);
    if (norm && e_msg && !dut.e_first) i_etag: assert ((loc == E) == (N != 0 ? F[N-1].tag == 2'd1 : in_msg && p_tag1));     // the message being given addresses is the one followed, or not, on the bus too
    if (norm && loc == E && !dut.e_first) i_seen2: assert (seen);
    if (in_msg && p_tag1 && N != 0 && h_left != 0) i_ptag: assert (F[0].tag == 2'd1 && !(F[0].first && beat == 0));
    if (N != 0 && beat != 0) i_ptag2: assert (!F[0].first || p_tag1 == (F[0].tag == 2'd1));
    if (N != 0 && in_msg) i_ptag3: assert (p_tag1 == (F[0].tag == 2'd1));
    // ---- what the outside sees
    if (wb && !cur.bell && in_msg && p_tag1 && kl && h_i == t_i) begin
      a_line_data: assert (D == td);
      a_line_head: assert (cur.p == t_p && {h_k, h_run, h_lot} == {t_k, t_run, t_lot});
      a_line_last: assert ((h_i + 8'd1 == h_n) == t_last);
    end
    if (hdr_beat && cur.tag == 2'd1) begin
      if (kl) a_h_lot: assert (D[127:64] == {t_k, t_run, t_lot} && D[135:128] == tn && cur.p == t_p);
      else a_cr_value: assert (D[256 + 16*ci +: 16] == cv && 8'(ci) < D[143:136] && cur.p == wp);
      a_cr_n: assert (D[143:136] == 8'(tc));                    // tc: how many were waiting when the message was made
      if (kl && 5'(ci) >= tc) a_cr_zero: assert (D[256 + 16*ci +: 16] == 0);
      a_crc: assert (D[191:160] == ~(crc_line({D[511:192], 32'd0, D[159:0]}) ^ dut.crc_advance(t_s)));
    end
    if (idle && p_on && !x_cr) a_idle: assert (loc == NONE || loc == BUS || loc == DONE);     // "nothing to send": all has been given to the bus
    if (idle && p_on) a_idle_lines: assert (left_all == 0 || N != 0);
  end

  // ---------------------------------------------------------------- credits: none made up, none doubled. `cr_in`: credits of wp taken since the last message for wp
  logic [5:0] cr_in;
  always_ff @(posedge clk) cr_in <= rst || !on ? '0 : (dut.take && dut.t_p == wp ? '0 : cr_in) + 6'(dut.c0_writes && dut.c0_p == wp);
  always_comb if (started) i_cr_in: assert (cr_in == 6'(dut.cr_n[wp]));
`ifdef COVER
`ifdef EASY
  // a simple case chosen for the solver (more assumptions, never fewer): two participants, everybody ready, lines with few bits
  always_comb begin
    assume (me == 0 && ring_a == 4'd9 && active == 9'h002 && wp == 4'd1 && session == 16'd1 && high == 0 && m_awready && m_wready && credit_wait == 16'd2);
    assume (tx_d[511:8] == 0 && tx_corsa == 0 && tx_k == 0 && head_from == '0 && m_bresp == 0 && !tx_self && tx_a == 8'd1 && cr_a == 8'd1);
  end
`endif
  // the proof is not empty: from the reset, with every assumption in force, these things do happen
  logic was_out, c_bell, c_line; always_ff @(posedge clk) begin was_out <= !rst && (was_out || (wb && !cur.bell)); c_bell <= !rst && (c_bell || (ours && cur.bell && D8[23:0] == 24'd3)); end
  always_comb if (started) begin
    c_line2: cover (wb && !cur.bell && in_msg && p_tag1 && kl && h_i == t_i && t_i == 8'd1);     // the line followed goes out, second of its lot
    c_credit: cover (hdr_beat && cur.tag == 2'd1 && kind && D[143:136] == 8'd2 && ci == 4'd1);      // the credit followed goes out, second in its header
    c_both: cover (hdr_beat && cur.tag == 2'd1 && kl && D[143:136] != 0);                           // lines and credits in one message
    c_bell3: cover (ours && cur.bell && D8[23:0] == 24'd3);                                         // the bell of a message with 2 lines
    c_again: cover (c_bell && idle && p_on && loc == DONE);                                         // all given, nothing to send
    c_quiet: cover (quiet && was_out && p_on);                                                      // turned off after some work
    c_mid: cover (!on && !p_on && m_wvalid && !cur.bell && was_out);                                // turned off with data still to come out
    c_self: cover (self_v && self_line == 8'd1);
    c_elot: cover (e_lot); c_eoff: cover (e_off);
  end
`ifdef EASY
  // the same things as "it has never happened": the job wants this to be FALSE, that is a run where it happens (one question at one depth, much quicker)
  logic [5:0] got;
  always_ff @(posedge clk) got <= rst ? '0 : got | {!on && !p_on && m_wvalid && !cur.bell && was_out, quiet && was_out && p_on, c_bell && idle && p_on && loc == DONE, ours && cur.bell && D8[23:0] == 24'd3,
                                                hdr_beat && cur.tag == 2'd1 && kl && D[143:136] != 0, wb && !cur.bell && in_msg && p_tag1 && kl && h_i == t_i && t_i == 8'd1};
  always_comb if (started) begin v_line2: assert (!got[0]); v_both: assert (!got[1]); v_bell3: assert (!got[2]); v_again: assert (!got[3]); v_quiet: assert (!got[4]); v_mid: assert (!got[5]); end
`endif
`endif
endmodule
