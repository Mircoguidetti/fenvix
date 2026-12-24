// Exchange between FPGAs, the sender: lines and credits of the machine -> messages and bells in the memory of the host (AW, W, B).
// Contract: docs/rtl-fpga/scambio-pcim/SCAMBIO.md. Participants: 0-7 the FPGAs, 8 the host.
//
//   lines -> buffer + CRC -> whole lots -> PREPARE (room in the ring, credits, header) -> ISSUE (AW) -> W
//                               waiting credits ---^                       bells (they go first) ---^
//
// A message leaves only if the ring has room for all of it. The bell comes after the lines, on the same AWID.
// When `on` goes to 0 no more addresses leave; those already given get their data, the right ones (the bell may already be in the
// queue), then `quiet` rises. A message stopped halfway stays without a bell.
module fnxs_send #(
  parameter int BB = 9,                    // log2 of the lines of the buffer
  parameter int MAX_WRITES = 32,             // outstanding writes, at most
  parameter logic [23:0] POS0 = '0         // first position (not 0 only in the tests)
) (
  input  logic         clk, rst, on,
  output logic         quiet, idle,     // nothing outstanding; nothing to send (the repeated bells do not count)
  // configuration, still while on
  input  logic [2:0]   me,
  input  logic [3:0]   ring_a,           // log2 of the lines of a ring
  input  logic [15:0]  session,
  input  logic [8:0]   active,             // without myself
  input  logic [15:0]  credit_wait,             // cycles a credit waits for a message
  input  logic [8:0][63:0] ring, bell,
  // lines of the machine for the other participants
  input  logic         tx_v,
  output logic         tx_pronto,
  input  logic         tx_self,             // the line is for myself: here we check that the lot is well made, then it turns back
  input  logic [7:0]   tx_a, tx_riga,
  input  logic [15:0]  tx_lotto, tx_corsa,
  input  logic [31:0]  tx_k,
  input  logic         tx_ultima,
  input  logic [511:0] tx_d,
  // the lines for myself, one cycle later; a wrong one, and those after it in the same lot, do not pass
  output logic         self_v,
  output logic [15:0]  self_lot, self_run,
  output logic [31:0]  self_k,
  output logic [7:0]   self_line,
  output logic         self_last,
  output logic [511:0] self_d,
  // credits to give back to the other participants
  input  logic         cr_v,
  output logic         cr_pronto,
  input  logic [7:0]   cr_a,
  input  logic [15:0]  cr_lotto,
  // from and to the receiver
  input  logic [8:0][23:0] head_to,       // p has read, from my ring towards it, up to here
  output logic [8:0][23:0] tail_to,        // where I write the next message for p
  input  logic [8:0][23:0] head_from,      // I have read, from the ring of p, up to here
  // events: errors and counters
  output logic         e_bresp, e_off, e_lot,
  output logic         n_message, n_line, n_credits_only, n_bell, n_full,
  // AXI4, write channels
  output logic         m_awvalid, input logic m_awready,
  output logic [63:0]  m_awaddr, output logic [7:0] m_awlen,
  output logic         m_wvalid, input logic m_wready,
  output logic [511:0] m_wdata, output logic [63:0] m_wstrb, output logic m_wlast,
  input  logic         m_bvalid, input logic [1:0] m_bresp
);
  `include "fnxs_crc.svh"
  localparam int LD = 6, LM = 2, LF = 3;   // log2: ready lots, ready messages, bursts waiting for their data

  logic clear;                            // everything except the bus starts again at each turn-on
  assign clear = rst || !on;

  function automatic logic [3:0] participant(input logic [7:0] a);   // number of the machine -> participant; 9 = nobody
    participant = a == 8'd255 ? 4'd8 : a < 8'd8 ? a[3:0] : 4'd9;
  endfunction
  function automatic logic [23:0] in_ring(input logic [3:0] a, input logic [23:0] pos);
    in_ring = pos & ((24'd1 << a) - 24'd1);
  endfunction
  // the first bit set starting at `from`, going round over 9
  function automatic logic [3:0] round_robin(input logic [8:0] v, input logic [3:0] from);
    round_robin = 4'd0;
    for (int i = 8; i >= 0; i--) if (v[i]) round_robin = 4'(i);
    for (int i = 8; i >= 0; i--) if (v[i] && 4'(i) >= from) round_robin = 4'(i);
  endfunction

  // ================================================================ lines of the machine -> buffer
  logic         i_v, i_self, i_last;
  logic [7:0]   i_a, i_line;
  logic [15:0]  i_lot, i_run;
  logic [31:0]  i_k;
  logic [511:0] i_d;
  always_ff @(posedge clk) begin
    i_v <= tx_v && tx_pronto && !clear;
    i_self <= tx_self; i_a <= tx_a; i_line <= tx_riga; i_lot <= tx_lotto; i_run <= tx_corsa; i_k <= tx_k;
    i_last <= tx_ultima; i_d <= tx_d;
  end

  logic         c0_v;                      // the credit that has just arrived
  logic [3:0]   c0_p;
  wire          c0_known = c0_p != 4'd9 && active[c0_p];
  logic         midway, discard;             // halfway through a lot; the current lot is to be discarded
  logic [7:0]   l_a, l_line;               // the current lot, and the line that must arrive
  logic [15:0]  l_lot, l_run;
  logic [31:0]  l_k;
  logic [BB:0]  w, w0, r;                  // next line to write, the start of the lot, next one to read
  wire [3:0]    i_p = participant(i_a);
  wire          i_known = i_self || (i_p != 4'd9 && active[i_p]);
  wire          i_right = i_line != 8'd255 && (midway
                  ? i_line == l_line && i_a == l_a && i_lot == l_lot && i_run == l_run && i_k == l_k
                  : i_line == 8'd0);
  wire          i_good = i_v && !discard && i_right && i_known && !i_self;
  assign self_v = i_v && i_self && !discard && i_right;
  assign {self_lot, self_run, self_k, self_line, self_last, self_d} = {i_lot, i_run, i_k, i_line, i_last, i_d};
  always_ff @(posedge clk) begin
    e_lot  <= !clear && i_v && !discard && !i_right;
    e_off <= !clear && ((i_v && !discard && i_right && !i_known) || (c0_v && !c0_known));
    if (clear) begin midway <= 1'b0; discard <= 1'b0; w <= '0; w0 <= '0; end
    else if (i_v) begin
      midway <= !i_last;
      l_line <= i_line + 8'd1;
      if (!midway) begin l_a <= i_a; l_lot <= i_lot; l_run <= i_run; l_k <= i_k; end
      discard <= !i_last && (discard || !i_right || !i_known);
      if (i_good) begin
        w <= w + 1'b1;
        if (i_last) w0 <= w + 1'b1;
      end else w <= w0;                    // the whole lot is discarded (for myself: w = w0)
    end
  end
  // 4 lines of margin: those already accepted that `w` does not count yet
  wire [BB:0] used_lines = w - r;
  logic [LD:0] dw, dr;                     // ready lots: written, read
  wire [LD:0] lots = dw - dr;
  always_ff @(posedge clk)
    tx_pronto <= !clear && used_lines < (BB+1)'((1 << BB) - 4) && lots < (LD+1)'((1 << LD) - 6);

  logic [511:0] buf_m [0:(1<<BB)-1];
  logic [511:0] buf_q;
  logic         buf_en;
  logic [BB-1:0] buf_ra;
  always_ff @(posedge clk) begin
    if (i_v) buf_m[w[BB-1:0]] <= i_d;
    if (buf_en) buf_q <= buf_m[buf_ra];
  end

  // ---------------------------------------------------------------- CRC of the lines, three stages, and ready lots
  localparam int BL = 4 + 16 + 16 + 32 + 8 + BB;
  logic [255:0]  y1_p;
  logic [31:0]   y2_b, y3_s;
  logic          y1_v, y2_v, y1_first, y2_first, y1_end, y2_end, y3_end;
  logic [BL-1:0] y1_l, y2_l, y3_l;
  always_ff @(posedge clk) begin
    y1_v <= i_good; y1_first <= !midway; y1_end <= i_good && i_last; y1_p <= crc_pieces(i_d);
    y1_l <= {i_p, i_lot, i_run, i_k, i_line + 8'd1, w0[BB-1:0]};
    y2_v <= y1_v; y2_first <= y1_first; y2_end <= y1_end; y2_b <= crc_join(y1_p); y2_l <= y1_l;
    if (y2_v) y3_s <= crc_advance(y2_first ? 32'hFFFF_FFFF : y3_s) ^ y2_b;
    y3_end <= y2_end; y3_l <= y2_l;
    if (clear) begin y1_v <= 1'b0; y1_end <= 1'b0; y2_v <= 1'b0; y2_end <= 1'b0; y3_end <= 1'b0; end
  end
  logic [BL+31:0] lf [0:(1<<LD)-1];
  always_ff @(posedge clk) begin
    if (y3_end) lf[dw[LD-1:0]] <= {y3_l, y3_s};
    if (clear) dw <= '0; else if (y3_end) dw <= dw + 1'b1;
  end

  // ================================================================ waiting credits: at most 16 per participant
  logic [15:0]  c0_l;
  logic [8:0][4:0] cr_n;
  logic [8:0][15:0] cr_age;
  logic [8:0]   cr_expired, cr_any;
  logic         take;                    // PREPARE takes all the credits of `t_p`
  logic [3:0]   t_p;
  wire          c0_goes = c0_v && (!c0_known || (cr_n[c0_p] != 5'd16 && !(take && t_p == c0_p)));
  wire          c0_writes = c0_goes && c0_known;
  assign cr_pronto = !c0_v && !clear;
  always_ff @(posedge clk) begin
    if (clear) c0_v <= 1'b0;
    else if (cr_pronto) c0_v <= cr_v;
    else if (c0_goes) c0_v <= 1'b0;
    if (cr_pronto) begin c0_p <= participant(cr_a); c0_l <= cr_lotto; end
    for (int p = 0; p < 9; p++) begin
      if (clear || (take && t_p == 4'(p))) begin cr_n[p] <= '0; cr_age[p] <= '0; end
      else begin
        if (c0_writes && c0_p == 4'(p)) cr_n[p] <= cr_n[p] + 5'd1;
        if (cr_n[p] != 0 && cr_age[p] != 16'hFFFF) cr_age[p] <= cr_age[p] + 16'd1;
      end
      cr_expired[p] <= !clear && !(take && t_p == 4'(p)) && cr_n[p] != 0 && (cr_age[p] >= credit_wait || cr_n[p] == 5'd16);
    end
  end
  always_comb for (int p = 0; p < 9; p++) cr_any[p] = cr_n[p] != 0;
  // sixteen small memories, one per place in the header: this way they are all read together
  logic [255:0] cr_all;
  generate for (genvar g = 0; g < 16; g++) begin : g_cr
    logic [15:0] m [0:15];
    always_ff @(posedge clk) if (c0_writes && cr_n[c0_p][3:0] == 4'(g)) m[c0_p] <= c0_l;
    assign cr_all[g*16 +: 16] = 5'(g) < cr_n[t_p] ? m[t_p] : 16'd0;
  end endgenerate

  // ================================================================ PREPARE: one message every 4 cycles
  typedef enum logic [1:0] {P_CHOOSE, P_COUNT, P_DECIDE, P_DO} p_state_t;
  p_state_t     ps;
  logic         turn;                     // 1: look first at the credits alone
  logic         t_data;
  logic [3:0]   rr_credits;
  logic [BL+27:0] t_l;                     // the lot at the front, without the participant
  logic [23:0]  t_used;
  logic [8:0]   t_lines;                   // header included
  logic [8:0][23:0] tail;                  // next position to take
  wire [31:0]   t_s = t_l[31:0];
  wire [BB-1:0] t_w = t_l[32 +: BB];
  wire [7:0]    t_n = t_l[32+BB +: 8];
  wire [31:0]   t_k = t_l[40+BB +: 32];
  wire [15:0]   t_run = t_l[72+BB +: 16];
  wire [15:0]   t_lot = t_l[88+BB +: 16];
  wire [BL+31:0] front = lf[dr[LD-1:0]];

  localparam int BM = 1 + 4 + 24 + 9 + BB; // {credits only, participant, position, lines, first line in the buffer}
  logic [LM:0]  mw, mr, hr;                // ready messages: written, read by ISSUE, headers read by W
  logic [2:0]   z_n;                       // messages between PREPARE and the queue
  wire [LM:0]   m_occ = mw - hr;
  wire          m_room = 4'(m_occ) + 4'(z_n) < 4'(1 << LM);
  assign take = ps == P_DO;
  wire          t_full = t_used + 24'(t_lines) > (24'd1 << ring_a);
  logic         no_room;               // the last attempt of the lot at the front
  always_ff @(posedge clk) begin
    n_full <= !clear && no_room;
    if (clear) no_room <= 1'b0; else if (ps == P_DECIDE && t_data) no_room <= t_full;
    if (clear) begin
      ps <= P_CHOOSE; turn <= 1'b0; rr_credits <= '0; dr <= '0;
      for (int p = 0; p < 9; p++) tail[p] <= POS0;
    end else case (ps)
      P_CHOOSE: begin
        t_l <= front[BL+27:0];
        if (m_room) begin
          turn <= !turn && dw != dr;     // a lot and then, if any have expired, some credits
          if (!turn && dw != dr) begin
            t_data <= 1'b1; t_p <= front[BL+31 -: 4]; ps <= P_COUNT;
          end else if (cr_expired != 0) begin
            t_data <= 1'b0; t_p <= round_robin(cr_expired, rr_credits); ps <= P_COUNT;
          end
        end
      end
      P_COUNT: begin
        if (!t_data) rr_credits <= t_p == 4'd8 ? 4'd0 : t_p + 4'd1;
        t_used <= tail[t_p] - head_to[t_p];
        t_lines <= t_data ? {1'b0, t_n} + 9'd1 : 9'd1;
        ps <= P_DECIDE;
      end
      P_DECIDE: ps <= t_full ? P_CHOOSE : P_DO;
      default: begin
        tail[t_p] <= tail[t_p] + 24'(t_lines);
        if (t_data) dr <= dr + 1'b1;
        ps <= P_CHOOSE;
      end
    endcase
  end
  assign tail_to = tail;

  // ---------------------------------------------------------------- header, and its CRC in three stages
  logic         z1_v, z2_v, z3_v;
  /* verilator lint_off UNUSEDSIGNAL */  // the bytes of the crc are written again
  logic [511:0] z1_h, z2_h, z3_h;
  /* verilator lint_on UNUSEDSIGNAL */
  logic [31:0]  z1_s, z2_s, z3_c;
  logic [255:0] z2_p;
  logic [BM-1:0] z1_m, z2_m, z3_m;
  assign z_n = 3'(z1_v) + 3'(z2_v) + 3'(z3_v) + 3'(ps != P_CHOOSE);
  always_ff @(posedge clk) begin
    z1_v <= take && !clear; z2_v <= z1_v && !clear; z3_v <= z2_v && !clear;
    z1_h <= {cr_all, 64'd0, 32'd0, 16'd0, 3'd0, cr_n[t_p], t_data ? t_n : 8'd0,
             t_data ? {t_k, t_run, t_lot} : 64'd0, 5'd0, me, tail[t_p], session, 16'h5846};
    z1_s <= t_data ? t_s : 32'hFFFF_FFFF;
    z1_m <= {!t_data, t_p, tail[t_p], t_lines, t_w};
    z2_h <= z1_h; z2_m <= z1_m; z2_p <= crc_pieces(z1_h); z2_s <= crc_advance(z1_s);
    z3_h <= z2_h; z3_m <= z2_m; z3_c <= ~(crc_join(z2_p) ^ z2_s);
  end
  logic [511:0]  hf [0:(1<<LM)-1];
  logic [BM-1:0] mf [0:(1<<LM)-1];
  always_ff @(posedge clk) begin
    if (z3_v) begin
      hf[mw[LM-1:0]] <= {z3_h[511:192], z3_c, z3_h[159:0]};
      mf[mw[LM-1:0]] <= z3_m;
    end
    if (clear) mw <= '0; else if (z3_v) mw <= mw + 1'b1;
  end

  // ================================================================ bells to ring
  typedef enum logic [1:0] {E_CHOOSE, E_BELL, E_LINES} e_state_t;
  e_state_t     es;                        // ISSUE, below
  logic [3:0]   e_p;
  logic [8:0]   to_ring, again;             // new things to say; repetitions
  logic [8:0][23:0] tail_told, head_told;
  logic [8:0]   repeat_timer;
  logic [3:0]   rr_again, rr_bell;
  logic         search;
  logic [8:0]   head_behind;               // to be said again before the writer runs out of room
  always_ff @(posedge clk)
    for (int p = 0; p < 9; p++)
      head_behind[p] <= !clear && !(es == E_BELL && e_p == 4'(p)) && head_from[p] - head_told[p] >= (24'd1 << ring_a) >> 2;

  // ================================================================ ISSUE: the addresses
  logic [63:0]  e_base;
  logic [23:0]  e_pos;
  logic [8:0]   e_rest;
  logic         e_first, e_credits_only;
  logic [LM-1:0] e_h;                      // its header
  logic [BB-1:0] e_w;
  logic [$clog2(MAX_WRITES+1)-1:0] outstanding;
  // bursts waiting for their data, from the cycle in which the address rises (AXI4: WVALID must not wait for AWREADY): {bell, first, beats, first line in the buffer, head and tail or number of the header}
  localparam int BF = 1 + 1 + 7 + BB + 48;
  logic [BF-1:0] ff [0:(1<<LF)-1];
  logic [LF:0]   fw, fr;
  wire [LF:0]    f_occ = fw - fr;
  wire          aw_ok = m_awvalid && m_awready;
  wire          issue_ok = (!m_awvalid || m_awready) && f_occ < (LF+1)'(1 << LF)
                            && 32'(outstanding) + 32'(m_awvalid) < MAX_WRITES;
  wire [6:0]    al_4k = 7'd64 - {1'b0, e_pos[5:0]};
  wire [6:0]    e_len = e_rest > 9'(al_4k) ? al_4k : e_rest[6:0];
  wire [8:0]    bells_due = to_ring | again;
  wire [3:0]    s_p = round_robin(bells_due, rr_bell);
  wire [BM-1:0] mt = mf[mr[LM-1:0]];
  wire [3:0]    mt_p = mt[BB+33 +: 4];
  always_ff @(posedge clk) begin
    n_bell <= 1'b0; n_message <= 1'b0; n_credits_only <= 1'b0;
    // the bus: turning off does not clear it
    if (rst) begin m_awvalid <= 1'b0; fw <= '0; outstanding <= '0; e_bresp <= 1'b0; end
    else begin
      if (m_awready) m_awvalid <= 1'b0;
      outstanding <= outstanding + ($bits(outstanding))'(aw_ok) - ($bits(outstanding))'(m_bvalid);
      e_bresp <= m_bvalid && m_bresp != 2'd0;
    end
    if (clear) begin
      es <= E_CHOOSE; to_ring <= '0; again <= '0; mr <= '0; rr_bell <= '0; rr_again <= '0; repeat_timer <= '0; search <= 1'b0;
      for (int p = 0; p < 9; p++) begin tail_told[p] <= POS0; head_told[p] <= POS0; end
    end else begin
      // one repetition every 512 cycles, going round the active participants
      repeat_timer <= repeat_timer + 9'd1;
      if (repeat_timer == '1) search <= 1'b1;
      if (search) begin
        rr_again <= rr_again == 4'd8 ? 4'd0 : rr_again + 4'd1;
        if (active[rr_again]) begin again[rr_again] <= 1'b1; search <= 1'b0; end
      end
      to_ring <= to_ring | (head_behind & active);
      case (es)
        E_CHOOSE:
          if (bells_due != 0) begin
            e_p <= s_p; e_base <= bell[s_p]; rr_bell <= s_p == 4'd8 ? 4'd0 : s_p + 4'd1;
            es <= E_BELL;
          end else if (mw != mr) begin
            {e_credits_only, e_p, e_pos, e_rest, e_w} <= mt;
            e_base <= ring[mt_p]; e_first <= 1'b1; e_h <= mr[LM-1:0]; mr <= mr + 1'b1;
            es <= E_LINES;
          end
        E_BELL:
          if (issue_ok) begin
            m_awvalid <= 1'b1; m_awlen <= 8'd0; m_awaddr <= e_base | {58'd0, me, 3'd0};
            fw <= fw + 1'b1;
            ff[fw[LF-1:0]] <= {1'b1, 1'b0, 7'd1, {BB{1'b0}}, head_from[e_p], tail_told[e_p]};
            head_told[e_p] <= head_from[e_p];
            to_ring[e_p] <= 1'b0; again[e_p] <= 1'b0;
            n_bell <= 1'b1;
            es <= E_CHOOSE;
          end
        default:
          if (issue_ok) begin
            m_awvalid <= 1'b1; m_awlen <= {1'b0, e_len} - 8'd1;
            m_awaddr <= e_base | {34'd0, in_ring(ring_a, e_pos), 6'd0};
            fw <= fw + 1'b1;
            ff[fw[LF-1:0]] <= {1'b0, e_first, e_len, e_w, 48'(e_h)};
            e_first <= 1'b0; e_pos <= e_pos + 24'(e_len); e_rest <= e_rest - 9'(e_len);
            e_w <= e_w + BB'(e_len) - BB'(e_first);
            if (e_rest == 9'(e_len)) begin
              tail_told[e_p] <= e_pos + 24'(e_len); to_ring[e_p] <= 1'b1;
              n_message <= 1'b1; n_credits_only <= e_credits_only;
              es <= E_CHOOSE;
            end
          end
      endcase
    end
  end

  // ================================================================ W: the data, after their address and in the same order
  logic          g_v, g_bell, g_first;     // the current burst
  logic [6:0]    g_rest;
  logic [BB-1:0] g_w;
  logic [47:0]   g_c;
  logic          s_v, s_bell, s_first, s_last;
  logic [511:0]  s_h;
  wire           moves = !m_wvalid || m_wready;
  wire           g_last = g_rest == 7'd1;
  wire           g_line = g_v && !g_bell && !g_first;
  assign buf_en = moves && g_line;
  assign buf_ra = g_w;
  always_ff @(posedge clk) begin
    n_line <= buf_en && !clear;
    if (clear) r <= '0; else if (buf_en) r <= r + 1'b1;
    if (clear) hr <= '0; else if (moves && g_v && g_first) hr <= hr + 1'b1;
    if (rst) begin g_v <= 1'b0; fr <= '0; s_v <= 1'b0; m_wvalid <= 1'b0; end
    else begin
      if (moves) begin
        s_v <= g_v; s_bell <= g_bell; s_first <= g_first; s_last <= g_last;
        s_h <= g_bell ? {8{session, g_c}} : hf[g_c[LM-1:0]];
        m_wvalid <= s_v; m_wlast <= s_last;
        m_wdata <= s_bell || s_first ? s_h : buf_q;
        m_wstrb <= s_bell ? 64'hFF << {me, 3'd0} : '1;
        if (g_v) begin
          g_rest <= g_rest - 7'd1; g_first <= 1'b0;
          if (!g_first) g_w <= g_w + 1'b1;
        end
      end
      if (!g_v || (moves && g_last)) begin
        g_v <= fw != fr;
        {g_bell, g_first, g_rest, g_w, g_c} <= ff[fr[LF-1:0]];
        if (fw != fr) fr <= fr + 1'b1;
      end
    end
  end

  assign quiet = !on && !m_awvalid && fw == fr && !g_v && !s_v && !m_wvalid && outstanding == 0;
  always_ff @(posedge clk)
    idle <= !clear && !tx_v && !i_v && !midway && !y1_v && !y2_v && !y3_end && dw == dr && !c0_v && cr_any == 0
              && z_n == 0 && mw == mr && es != E_LINES && to_ring == 0 && head_behind == 0;
endmodule
