// NOT USED any more: first harness of the sender, bounded checks only. Replaced by send_ind.sv, which proves the same things for any number of cycles.
// fnxs_send between a machine that may do anything with its lines (also wrong ones), a receiver side that moves `head_to` and `head_from`
// forward as the contract says, and an AXI4 slave with free READY and free delays.
// One participant (`wp`), one of its lines (`wn`), one of its credits (`wc`) are followed; they are constants of any value, so what holds for
// them holds for all. Everything is seen from the ports.
`ifndef BB
`define BB 4
`endif
`ifndef MAXL
`define MAXL 3
`endif
`ifndef PAGE
`define PAGE 64
`endif
`ifndef AMIN
`define AMIN 6
`define AMAX 7
`endif
`ifndef MAXW
`define MAXW 32
`endif
module send_props (
  input logic clk, rst, on, tx_v, tx_ultima, cr_v, m_awready, m_wready, m_bvalid,
  input logic [7:0] tx_a, tx_riga, cr_a, input logic [15:0] tx_lotto_f, tx_corsa_f, cr_lotto_f, input logic [31:0] tx_k_f, input logic [511:0] tx_d_in,
  input logic [1:0] m_bresp, input logic [8:0][23:0] head_to_in, head_from_in
);
  `include "fnxs_crc.svh"
`ifdef NARROW
  wire [511:0] tx_d = {{(512-`NARROW){1'b0}}, tx_d_in[`NARROW-1:0]};   // the other bits at 0: for the properties that do not look at the data
`else
  wire [511:0] tx_d = tx_d_in;
`endif
  localparam logic [23:0] POS0 = `ifdef POS0 `POS0 `else 24'd0 `endif;
  // SMALL: a fixed FPGA, a few participants, few bits in the fields that are only carried along. Without it everything is free.
  (* anyconst *) logic [2:0] me_f; (* anyconst *) logic [3:0] ring_a; (* anyconst *) logic [15:0] session_f, credit_wait_f;
  (* anyconst *) logic [8:0] active_f; (* anyconst *) logic [37:0] high_f;
  (* anyconst *) logic [3:0] wp_f; (* anyconst *) logic [5:0] wn, wc;
`ifdef SMALL
  wire [2:0] me = 3'd`ME; wire [15:0] session = {14'h1234, session_f[1:0]}, credit_wait = {14'd0, credit_wait_f[1:0]};
  localparam logic [8:0] ACT = 9'b`ACT;
  wire [8:0] active = active_f & ACT; wire [37:0] high = 38'h2A; wire [3:0] wp = 4'd`WP;
  wire [15:0] tx_lotto = {14'd0, tx_lotto_f[1:0]}, tx_corsa = {15'd0, tx_corsa_f[0]}, cr_lotto = {14'd0, cr_lotto_f[1:0]};
  wire [31:0] tx_k = {31'd0, tx_k_f[0]};
`else
  localparam logic [8:0] ACT = '1;
  wire [2:0] me = me_f; wire [15:0] session = session_f, credit_wait = credit_wait_f;
  wire [8:0] active = active_f; wire [37:0] high = high_f; wire [3:0] wp = wp_f;
  wire [15:0] tx_lotto = tx_lotto_f, tx_corsa = tx_corsa_f, cr_lotto = cr_lotto_f; wire [31:0] tx_k = tx_k_f;
`endif
  logic [8:0][63:0] ring, bell;
  // each participant has 4 MiB: its ring at the start, its line of bells after 2 MiB (contract, §3: aligned to their length)
  always_comb for (int p = 0; p < 9; p++) begin ring[p] = {high, 4'(p), 22'd0}; bell[p] = {high, 4'(p), 22'h200000}; end

  logic quiet, idle, tx_pronto, self_v, self_last, cr_pronto, e_bresp, e_off, e_lot, n_message, n_line, n_credits_only, n_bell, n_full;
  logic m_awvalid, m_wvalid, m_wlast; logic [63:0] m_awaddr, m_wstrb; logic [7:0] m_awlen; logic [511:0] m_wdata, self_d;
  logic [15:0] self_lot, self_run; logic [31:0] self_k; logic [7:0] self_line; logic [8:0][23:0] head_to, tail_to, head_from;
  wire tx_self = tx_a == {5'd0, me};
  wire tx = tx_v && tx_pronto, cr = cr_v && cr_pronto;
  fnxs_send #(.BB(`BB), .POS0(POS0), .MAX_WRITES(`MAXW)) dut (.tx_v(tx), .*);

  // ================================================================ start, turning on and off
  logic started = 1'b0, p_on, p_quiet;
  always_ff @(posedge clk) begin started <= 1'b1; p_on <= on && !rst; p_quiet <= quiet; end
  always_comb begin
    assume (rst == !started);
    assume (ring_a >= `AMIN && ring_a <= `AMAX);
    assume (!active[me] && wp < 4'd9 && active[wp]);
    if (!started) assume (!on);
    if (started && on && !p_on) assume (p_quiet);             // turned on only when stopped (rule 7, enforced by fnxs_exchange)
    if (cr_v) assume (cr_a != {5'd0, me});                    // turned back by fnxs_exchange
    if (tx_v && tx_riga != 8'd255) assume (tx_riga < 8'(`MAXL));  // lots no longer than the buffer allows here (255 of 512 in the real one)
    if (tx_v && tx_riga == 8'(`MAXL - 1)) assume (tx_ultima);
  end
  wire start = on && !p_on;                    // the scoreboard starts again
  wire live = started && on && p_on;

  function automatic logic [3:0] who(input logic [7:0] a); who = a == 8'd255 ? 4'd8 : a < 8'd8 ? a[3:0] : 4'd9; endfunction
  function automatic logic known(input logic [7:0] a); known = who(a) != 4'd9 && active[who(a)]; endfunction

  // ================================================================ what the machine hands over: only whole, well made lots count
  logic mid, bad; logic [7:0] l_a, l_next; logic [15:0] l_lot, l_run; logic [31:0] l_k;
  logic [5:0] in_n, in_t;                      // lines for wp: of finished lots; the same plus the lot in progress
  logic [511:0] w_d; logic [15:0] w_lot, w_run; logic [31:0] w_k; logic [7:0] w_line; logic w_last;
  wire line_right = tx_riga != 8'd255 && (mid ? tx_riga == l_next && tx_a == l_a && tx_lotto == l_lot && tx_corsa == l_run && tx_k == l_k : tx_riga == 0);
  wire is_bad = mid && bad;
  wire line_good = !is_bad && line_right && (tx_self || known(tx_a));
  logic x_self, x_elot, x_eoff, x2_elot, x2_eoff; logic [591:0] x_l;
  logic [5:0] cin_n; logic [15:0] w_cr;
  logic c_bad_credit, x_cr;
  wire [5:0] cin_b = start ? 6'd0 : cin_n;     // a credit may be taken in the very first cycle; a line may not
  always_ff @(posedge clk) begin
    x_self <= tx && tx_self && !is_bad && line_right && on; x_l <= {tx_lotto, tx_corsa, tx_k, tx_riga, tx_ultima, tx_d, 7'd0};
    x_elot <= on && tx && !is_bad && !line_right; x_eoff <= on && tx && !is_bad && line_right && !tx_self && !known(tx_a);
    x2_elot <= x_elot; x2_eoff <= x_eoff || c_bad_credit;
    c_bad_credit <= on && cr && !known(cr_a); x_cr <= on && cr;
    if (start) begin mid <= 1'b0; bad <= 1'b0; in_n <= '0; in_t <= '0; cin_n <= '0; end    // turned off, the counts stay: the bus still finishes
    if (on && tx) begin
      mid <= !tx_ultima; bad <= !tx_ultima && !line_good;
      if (!mid) begin l_a <= tx_a; l_lot <= tx_lotto; l_run <= tx_corsa; l_k <= tx_k; end
      l_next <= tx_riga + 8'd1;
      if (line_good && who(tx_a) == wp) begin
        in_t <= in_t + 6'd1; if (tx_ultima) in_n <= in_t + 6'd1;
        if (in_t == wn) begin w_d <= tx_d; w_lot <= tx_lotto; w_run <= tx_corsa; w_k <= tx_k; w_line <= tx_riga; w_last <= tx_ultima; end
      end else if (!line_good) in_t <= in_n;
    end
    if (on && cr && who(cr_a) == wp) begin cin_n <= cin_b + 6'd1; if (cin_b == wc) w_cr <= cr_lotto; end
  end
  always_comb if (started) begin
    assume (in_t < 6'd60 && cin_n < 6'd60);
    if (start) a_tx_late: assert (!tx);
    a_self: assert (self_v == x_self);
    if (self_v) a_self_d: assert ({self_lot, self_run, self_k, self_line, self_last, self_d, 7'd0} == x_l);
    if (live && !start) begin a_e_lot: assert (e_lot == x2_elot); a_e_off: assert (e_off == x2_eoff); end
  end

`ifdef FEW
  // few transactions, any timing: at most FEW lines, CREDITS credits, one turn-on and one turn-off in the whole run
  logic [3:0] f_l, f_c; logic f_off;
  always_ff @(posedge clk) begin
    if (rst) begin f_l <= '0; f_c <= '0; f_off <= 1'b0; end
    else begin f_l <= f_l + 4'(tx); f_c <= f_c + 4'(cr); f_off <= f_off || (p_on && !on); end
  end
  always_comb if (started) begin assume (f_l + 4'(tx) <= 4'd`FEW); assume (f_c + 4'(cr) <= 4'd`CREDITS); if (f_off) assume (!on); if (!f_off && !p_on) assume (on || !started); end
`endif

  // ================================================================ AW: every new address, and the queue of those waiting for their data
  logic was_aw; logic [63:0] was_awaddr; logic [7:0] was_awlen;
  always_ff @(posedge clk) begin was_aw <= !rst && m_awvalid && !m_awready; was_awaddr <= m_awaddr; was_awlen <= m_awlen; end
  wire raise = m_awvalid && !was_aw;           // a new address: it stays the same until it is taken
  wire [3:0] a_p = m_awaddr[25:22];
  wire a_bell = m_awaddr[21];
  wire [14:0] a_i = m_awaddr[20:6];            // place in the ring
  wire [23:0] ring_size = 24'd1 << ring_a;
  wire [23:0] a_after = 24'(a_i) + 24'(m_awlen) + 24'd1;
  logic [23:0] aw_pos;                         // wp: next position to be addressed
  logic [36:0] q [0:15]; logic [4:0] qw, qr;   // {bell, who, place, length}
  wire [27:0] q_in = {a_bell, a_p, a_i, m_awlen};
  logic [27:0] fifo [0:15];
  wire [4:0] q_n = qw - qr;
  wire q_empty = q_n == 0;
  wire [27:0] cur = q_empty ? q_in : fifo[qr[3:0]];
  wire wb = m_wvalid && m_wready;
  logic [6:0] n_aw, n_wl, n_out;               // taken and not answered: addresses, last beats; addresses raised
  always_ff @(posedge clk) begin
    if (rst) begin qw <= '0; qr <= '0; n_aw <= '0; n_wl <= '0; n_out <= '0; end
    else begin
      if (raise) begin fifo[qw[3:0]] <= q_in; qw <= qw + 5'd1; end
      if (wb && m_wlast) qr <= qr + 5'd1;
      n_aw <= n_aw + 7'(m_awvalid && m_awready) - 7'(m_bvalid); n_wl <= n_wl + 7'(wb && m_wlast) - 7'(m_bvalid);
      n_out <= n_out + 7'(raise) - 7'(m_bvalid);
    end
    if (start) aw_pos <= POS0; else if (raise && !a_bell && a_p == wp) aw_pos <= aw_pos + 24'(m_awlen) + 24'd1;
  end
  always_comb if (m_bvalid) assume (started && n_aw != 0 && n_wl != 0);        // an answer only after the address and the last beat
  always_comb if (started) begin
    if (was_aw) a_aw_stable: assert (m_awvalid && m_awaddr == was_awaddr && m_awlen == was_awlen);
    if (raise) begin
      a_aw_on: assert (p_on);                                                  // turned off: no new address
      a_aw_known: assert (m_awaddr[63:26] == high && a_p < 4'd9 && active[a_p]);
      a_aw_limit: assert (n_out < 7'(`MAXW));
      if (a_bell) a_aw_bell: assert (m_awaddr == (bell[a_p] | {58'd0, me, 3'd0}) && m_awlen == 0);
      else begin
        a_aw_ring: assert (m_awaddr[5:0] == 0 && a_after <= ring_size);        // inside the ring, never over its end
        a_aw_4k: assert ((24'(a_i) & 24'(`PAGE - 1)) + 24'(m_awlen) + 24'd1 <= 24'(`PAGE));
        if (a_p == wp) begin
          a_aw_place: assert (24'(a_i) == (aw_pos & (ring_size - 24'd1)));
          a_aw_room: assert (aw_pos + 24'(m_awlen) + 24'd1 - head_to[wp] <= ring_size);   // never on a line not read yet
        end
      end
    end
  end

  // ================================================================ W: beats against their address, and what the reader will find
  logic was_w; logic [511:0] was_wdata; logic [63:0] was_wstrb; logic was_wlast; logic [7:0] beat;
  always_ff @(posedge clk) begin
    was_w <= !rst && m_wvalid && !m_wready; was_wdata <= m_wdata; was_wstrb <= m_wstrb; was_wlast <= m_wlast;
    if (rst) beat <= '0; else if (wb) beat <= m_wlast ? 8'd0 : beat + 8'd1;
  end
  wire c_bell = cur[27]; wire [3:0] c_p = cur[26:23]; wire [7:0] c_len = cur[7:0];
  wire ours = wb && c_p == wp;
  logic [23:0] pos, told_tail, told_head;      // wp: next position written; what the last bell said
  logic in_msg; logic [7:0] h_n, h_i; logic [15:0] h_lot, h_run; logic [31:0] h_k;
  logic [5:0] out_n, cout_n;                   // lines and credits written for wp
  logic [31:0] crc_s, crc_want;
  wire [511:0] D = m_wdata;
  wire [7:0] d_n = D[135:128], d_c = D[143:136];
  wire [63:0] D8 = m_wdata[{me, 6'd0} +: 64];
  logic [23:0] hf_seen; wire [23:0] hf_now = p_on ? head_from[wp] : hf_seen;      // turned off, the receiver forgets: here not
  always_ff @(posedge clk) hf_seen <= start ? POS0 : hf_now;
  wire [5:0] wc_i = wc - cout_n;
  wire [31:0] hdr_s = crc_join(crc_pieces({D[511:192], 32'd0, D[159:0]}));
  always_ff @(posedge clk) begin
    if (start) begin pos <= POS0; told_tail <= POS0; told_head <= POS0; in_msg <= 1'b0; out_n <= '0; cout_n <= '0; end
    else if (ours) begin
      if (c_bell) begin told_tail <= D8[23:0]; told_head <= D8[47:24]; end
      else begin
        pos <= pos + 24'd1;
        if (!in_msg) begin
          in_msg <= d_n != 0; h_n <= d_n; h_i <= '0; h_lot <= D[79:64]; h_run <= D[95:80]; h_k <= D[127:96]; cout_n <= cout_n + 6'(d_c);
          crc_s <= 32'hFFFF_FFFF; crc_want <= ~D[191:160] ^ hdr_s;
        end else begin
          h_i <= h_i + 8'd1; out_n <= out_n + 6'd1; if (h_i + 8'd1 == h_n) in_msg <= 1'b0;
          crc_s <= crc_advance(crc_s) ^ crc_join(crc_pieces(D));
        end
      end
    end
  end
  logic crc_check; always_ff @(posedge clk) crc_check <= !rst && !start && ours && !c_bell && (in_msg ? h_i + 8'd1 == h_n : d_n == 0);
  always_comb if (started) begin
    if (was_w) a_w_stable: assert (m_wvalid && m_wdata == was_wdata && m_wstrb == was_wstrb && m_wlast == was_wlast);
    if (m_wvalid) begin
      a_w_after: assert (!q_empty || raise);                                   // never before its address has been offered
      a_w_last: assert (m_wlast == (beat == c_len));
      a_w_strb: assert (m_wstrb == (c_bell ? 64'hFF << {me, 3'd0} : '1));
    end
    if (ours && c_bell) begin
      a_bell_tail: assert (D8[23:0] == pos && !in_msg);                        // everything before `tail` is already on the bus, whole messages only
      a_bell_head: assert (D8[47:24] - told_head <= hf_now - told_head);   // never beyond what has been read, never backwards
      a_bell_session: assert (D8[63:48] == session);
    end
    if (ours && !c_bell && !in_msg) begin
      a_h_fixed: assert (D[15:0] == 16'h5846 && D[31:16] == session && D[55:32] == pos && D[63:56] == {5'd0, me});
      a_h_zero: assert (D[159:144] == 0 && D[255:192] == 0 && d_c <= 8'd16 && (d_n != 0 || (d_c != 0 && D[127:64] == 0)));
      for (int i = 0; i < 16; i++) if (8'(i) >= d_c) a_h_cr0: assert (D[256 + 16*i +: 16] == 0);
      a_cr_count: assert (cout_n + 6'(d_c) <= cin_n);                          // no credit made up or doubled
      if (wc >= cout_n && 8'(wc_i) < d_c) a_cr_value: assert (D[256 + 16*wc_i[3:0] +: 16] == w_cr);
      a_msg_whole: assert (out_n + 6'(d_n) <= in_n);                           // only lots that are whole
    end
    if (ours && !c_bell && in_msg && out_n == wn) begin
      a_line_data: assert (D == w_d);
      a_line_head: assert (h_lot == w_lot && h_run == w_run && h_k == w_k && h_i == w_line);
      a_line_last: assert ((h_i + 8'd1 == h_n) == w_last);
    end
    if (crc_check) a_crc: assert (crc_advance(crc_s) == crc_want);
    // `idle` comes one cycle late for a credit that has just been taken (x_cr); see RISULTATI.md
    if (live && !start && idle && !x_cr && q_empty && !m_wvalid && !raise) begin
      a_idle: assert (out_n == in_n && in_t == in_n && cout_n == cin_n && told_tail == pos);     // "nothing to send" is true
    end
    if (started && !rst && p_quiet && !on && !p_on) a_quiet_stays: assert (quiet);
    if (quiet) a_quiet: assert (!m_awvalid && !m_wvalid && n_out == 0 && q_empty && !on);
    a_queue: assert (q_n <= 5'd14);
  end

  // ================================================================ the other side: `head_to` moves up to what the bells said, `head_from` up to one ring
  // only for wp the exact value is followed; the others are bounded by what has been given to them in `tail_to`
  logic [8:0][23:0] p_to, p_from;
  always_comb for (int p = 0; p < 9; p++) begin
    head_to[p] = !p_on || !ACT[p] ? POS0 : head_to_in[p]; head_from[p] = !p_on || !ACT[p] ? POS0 : head_from_in[p];
    if (started && p_on) begin
      assume (head_to[p] - p_to[p] <= (4'(p) == wp ? told_tail : tail_to[p]) - p_to[p]);
      assume (head_from[p] - p_from[p] <= 24'(`MAXL + 1));
    end
  end
  always_ff @(posedge clk) begin p_to <= head_to; p_from <= head_from; end

`ifdef TIME
  // ================================================================ it does not block: with a bus that waits at most WAIT cycles ...
  function automatic logic [3:0] count(input logic v, input logic [3:0] n); count = v ? (n == 4'hF ? n : n + 4'd1) : 4'd0; endfunction
  logic [3:0] q_aw, q_w, q_b, q_to; logic [7:0] t_line, t_cr, t_bell, t_again;
  always_ff @(posedge clk) begin
    q_aw <= rst ? 4'd0 : count(m_awvalid && !m_awready, q_aw); q_w <= rst ? 4'd0 : count(m_wvalid && !m_wready, q_w);
    q_b <= rst ? 4'd0 : count(n_aw != 0 && n_wl != 0 && !m_bvalid, q_b);
    q_to <= !live ? 4'd0 : count(head_to[wp] != told_tail, q_to);
    // ... and a reader that reads within 8 cycles: a whole lot or a credit does not wait longer than this for its message to leave
    t_line <= !live || start || out_n == in_n || (ours && !c_bell) ? 8'd0 : t_line + 8'd1;
    t_cr <= !live || start || cout_n == cin_n || (ours && !c_bell) ? 8'd0 : t_cr + 8'd1;
    // whatever the readers do: a message is announced, and the head goes back
    t_bell <= !live || start || in_msg || (told_tail == pos && head_from[wp] - told_head < ring_size >> 2) || (ours && c_bell) ? 8'd0 : t_bell + 8'd1;
    t_again <= !live || start || (ours && c_bell) ? 8'd0 : t_again + 8'd1;
  end
  always_comb begin
    assume (q_aw <= `WAIT && q_w <= `WAIT && q_b <= 4'd2);
    assume (credit_wait <= 16'd4);
  end
  always_comb if (live) begin
    a_t_bell: assert (t_bell <= `TBELL);
`ifdef TAGAIN
    a_t_again: assert (t_again <= `TAGAIN);
`endif
  end
 `ifdef READS
  logic [8:0][3:0] q_o;
  always_ff @(posedge clk) for (int p = 0; p < 9; p++) q_o[p] <= !live || !active[p] ? 4'd0 : count(head_to[p] != tail_to[p], q_o[p]);
  always_comb begin assume (q_to <= 4'd8); for (int p = 0; p < 9; p++) if (4'(p) != wp) assume (q_o[p] <= 4'd14); end
  always_comb if (live) begin a_t_line: assert (t_line <= `TLINE); a_t_cr: assert (t_cr <= `TCR); end
 `endif
`endif

  always_comb if (started) begin
    c_line: cover (ours && !c_bell && in_msg && out_n == wn && wn == 6'd3);
    c_credits_ride: cover (ours && !c_bell && !in_msg && d_n != 0 && d_c == 8'd3);
    c_credits_alone: cover (ours && !c_bell && !in_msg && d_n == 0 && d_c == 8'd2);
    c_split: cover (raise && !a_bell && aw_pos != POS0 && a_i == 0);
    c_full: cover (live && n_full);
    c_drop: cover (e_lot && in_n != 0); c_off_mid: cover (!on && in_msg && m_wvalid && out_n != 0);
    c_idle: cover (live && !start && out_n == 6'd2 && told_tail == pos && idle);
    c_restart: cover (start && qw > 5'd2);
    c_head: cover (ours && c_bell && D8[47:24] != POS0 && told_tail != D8[23:0]);
  end
endmodule
