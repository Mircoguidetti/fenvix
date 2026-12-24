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
  typedef struct packed { logic bell; logic [3:0] p; logic [7:0] len; logic [23:0] pos; logic first; logic [8:0] rest; logic [47:0] c; logic [23:0] prev; } burst_t;
  logic [23:0] aw_pos;
  wire [23:0] aw_pos_n = a_ours && !a_bell ? aw_pos + 24'(m_awlen) + 24'd1 : aw_pos;
  // `first` and `rest` (lines of the same message still without an address) are taken from the module when the address appears
  wire [3:0] last_f = dut.fw - 4'd1;
  localparam int FC = 48, FW = FC + BB, FB = FW + 7;           // fields of dut.ff: content, line, beats, first, bell
  wire [FB+1:0] last_ff = dut.ff[last_f[2:0]];
  logic [23:0] hd_last;                        // wp: the head in the last bell whose address has appeared
  burst_t q_in;
  always_comb begin q_in.bell = a_bell; q_in.p = a_p; q_in.len = m_awlen; q_in.pos = aw_pos; q_in.first = last_ff[FB]; q_in.c = last_ff[47:0]; q_in.prev = hd_last; q_in.rest = dut.es == 2'd2 && !dut.e_first ? dut.e_rest : 9'd0; end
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
endmodule
