// Exchange between FPGAs, the receiver: bells and messages from the memory of the host (AR, R) -> lines and credits for the machine.
// Contract: docs/rtl-fpga/scambio-pcim/SCAMBIO.md. Participants: 0-7 the FPGAs, 8 the host.
//
//   polls (ID 24-31) -> tail and head of every participant -> ASK: one participant at a time, the whole span (ID 0-23)
//   answers, in any order -> buffer (the place is already reserved) and a summary of every line
//   CHECK: goes through the places in the order in which they were reserved; good -> DELIVER; if not, that participant is read again
//
// A place is freed only after the check has gone over it, that is after its answer has arrived, even if the line is to be discarded:
// otherwise a late answer would cover new lines already checked.
module fnxs_receive #(
  parameter int BB = 9,                    // log2 of the lines of the buffer
  parameter int NID = 24,                  // outstanding reads of lines, at most; the IDs after these belong to the polls
  parameter int BS = 18,                   // error 6 goes on after 2-3 times 2^BS cycles
  parameter logic [23:0] POS0 = '0
) (
  input  logic         clk, rst, on,
  output logic         quiet,
  // configuration, still while on
  input  logic [2:0]   me,
  input  logic [3:0]   ring_a,
  input  logic [15:0]  session,
  input  logic [8:0]   active,             // without myself
  input  logic [15:0]  cadence,            // cycles between two polls
  input  logic [63:0]  my_bell,
  input  logic [8:0][63:0] ring,
  // from and to the sender
  output logic [8:0][23:0] head_to,       // p has read, from my ring towards it, up to here
  input  logic [8:0][23:0] tail_to,        // how far I have written for p
  output logic [8:0][23:0] head_from,      // I have read, from the ring of p, up to here
  // to the machine
  output logic         o_v, input logic o_ready,
  output logic [15:0]  o_lot, o_run,
  output logic [31:0]  o_k,
  output logic [7:0]   o_line,
  output logic         o_last,
  output logic [511:0] o_d,
  output logic         cred_v, input logic cred_pronto,
  output logic [15:0]  cred_lotto,
  // events: errors and counters
  output logic         e_rresp, e_bell, e_stuck,
  output logic         n_message, n_line, n_reread,
  // AXI4, read channels
  output logic         m_arvalid, input logic m_arready,
  output logic [63:0]  m_araddr, output logic [7:0] m_arlen, output logic [4:0] m_arid,
  input  logic         m_rvalid, input logic [4:0] m_rid, input logic [511:0] m_rdata, input logic [1:0] m_rresp,
  input  logic         m_rlast
);
  `include "fnxs_crc.svh"
  localparam int NPOLL = 8;

  logic clear;
  assign clear = rst || !on;

  function automatic logic [3:0] round_robin(input logic [8:0] v, input logic [3:0] from);
    round_robin = 4'd0;
    for (int i = 8; i >= 0; i--) if (v[i]) round_robin = 4'(i);
    for (int i = 8; i >= 0; i--) if (v[i] && 4'(i) >= from) round_robin = 4'(i);
  endfunction

  // ================================================================ answers: one register, then buffer and summary
  logic         r1_v, r1_poll, r1_err;
  logic [4:0]   r1_t;
  logic [511:0] r1_d;
  always_ff @(posedge clk) begin
    r1_v <= m_rvalid && !clear; r1_poll <= m_rid >= 5'(NID); r1_t <= m_rid; r1_d <= m_rdata; r1_err <= m_rresp != 2'd0;
    e_rresp <= !rst && m_rvalid && m_rresp != 2'd0;
  end
  // for every outstanding read: first place in the buffer, position, from whom; lines arrived
  logic [NID-1:0]         busy;
  logic [NID-1:0][BB-1:0] t_base;
  logic [NID-1:0][23:0]   t_pos;
  logic [NID-1:0][3:0]    t_p;
  logic [NID-1:0][6:0]    t_arrived, t_done;  // arrived; arrived and with the summary written

  localparam int BR = 8 + 1 + 1 + 32 + 32; // {lines, right header, error, crc written, crc of the line}
  logic         r2_v, r3_v, r4_v, r2_err, r3_err;
  logic [4:0]   r2_t, r3_t, r4_t;
  logic [BB-1:0] r2_a, r3_a;
  logic [255:0] r2_p;
  logic [31:0]  r2_c, r3_c, r3_b;
  logic [7:0]   r2_n, r3_n;
  logic         r2_ok, r3_ok;
  wire          line_v = r1_v && !r1_poll;
  wire [6:0]    r1_i = t_arrived[r1_t];
  wire [BB-1:0] r1_a = t_base[r1_t] + BB'(r1_i);
  wire [7:0]    r1_from = t_p[r1_t] == 4'd8 ? 8'd255 : {4'd0, t_p[r1_t]};
  logic [511:0] buf_m [0:(1<<BB)-1];
  logic [BR-1:0] summary_m [0:(1<<BB)-1];
  always_ff @(posedge clk) begin
    if (line_v) buf_m[r1_a] <= r1_d;
    r2_v <= line_v && !clear; r2_t <= r1_t; r2_a <= r1_a; r2_err <= r1_err; r2_p <= crc_pieces(r1_d);
    r2_c <= r1_d[191:160]; r2_n <= r1_d[135:128];
    r2_ok <= r1_d[15:0] == 16'h5846 && r1_d[31:16] == session && r1_d[55:32] == t_pos[r1_t] + 24'(r1_i)
             && r1_d[63:56] == r1_from && r1_d[143:136] <= 8'd16;
    r3_v <= r2_v && !clear; r3_t <= r2_t; r3_a <= r2_a; r3_err <= r2_err; r3_b <= crc_join(r2_p); r3_c <= r2_c; r3_n <= r2_n;
    r3_ok <= r2_ok;
    if (r3_v) summary_m[r3_a] <= {r3_n, r3_ok, r3_err, r3_c, r3_b};
    r4_v <= r3_v && !clear; r4_t <= r3_t;
  end

  // ================================================================ polls of the bells
  logic [NPOLL-1:0] poll_busy;                  // IDs of the outstanding polls
  logic [3:0]     poll_n;                    // polls outstanding or still to be looked at
  logic [15:0]    poll_count;
  logic           poll_now;
  logic [511:0]   sf [0:NPOLL-1];
  logic [3:0]     sw, sr;
  logic [2:0]     poll_id;
  always_comb begin
    poll_id = 3'd0;
    for (int i = NPOLL-1; i >= 0; i--) if (!poll_busy[i]) poll_id = 3'(i);
  end
  wire poll_arrives = r1_v && r1_poll;
  always_ff @(posedge clk) begin
    if (poll_arrives) sf[sw[2:0]] <= r1_err ? 512'd0 : r1_d;      // session 0 on an error: not valid (see below)
    if (clear) sw <= '0; else if (poll_arrives) sw <= sw + 4'd1;
  end
  // one bell at a time in three steps: this way the comparison always sees the last value accepted
  logic [1:0]       gs;
  logic [7:0][63:0] g_c;
  logic [7:0]       g_val;
  logic [7:0][23:0] g_dc, g_dl, g_oc, g_ol;
  logic [8:0][23:0] tail;                  // p has written, in its ring towards me, up to here
  function automatic logic [3:0] who(input logic [2:0] i, input logic [2:0] self);
    who = i == self ? 4'd8 : {1'b0, i};      // my place belongs to the host
  endfunction
  wire [23:0] ring_size = 24'd1 << ring_a;
  always_ff @(posedge clk) begin
    e_bell <= 1'b0;
    if (clear) begin
      gs <= 2'd0; sr <= '0;
      for (int p = 0; p < 9; p++) begin tail[p] <= POS0; head_to[p] <= POS0; end
    end else case (gs)
      2'd0: if (sw != sr) begin g_c <= sf[sr[2:0]]; sr <= sr + 4'd1; gs <= 2'd1; end
      2'd1: begin
        for (int i = 0; i < 8; i++) begin
          g_val[i] <= active[who(3'(i), me)] && g_c[i][63:48] == session && g_c[i] != 64'd0;
          g_dc[i] <= g_c[i][23:0] - tail[who(3'(i), me)];          // how far it moves on
          g_dl[i] <= g_c[i][47:24] - head_to[who(3'(i), me)];
          g_oc[i] <= g_c[i][23:0] - head_from[who(3'(i), me)];     // lines to read: at most one ring
          g_ol[i] <= tail_to[who(3'(i), me)] - head_to[who(3'(i), me)];  // lines that p can still read
        end
        gs <= 2'd2;
      end
      default: begin
        for (int i = 0; i < 8; i++) if (g_val[i]) begin
          if (g_dc[i] != 0 && !g_dc[i][23]) begin
            if (g_oc[i] <= ring_size) tail[who(3'(i), me)] <= g_c[i][23:0]; else e_bell <= 1'b1;
          end
          if (g_dl[i] != 0 && !g_dl[i][23]) begin
            if (g_dl[i] <= g_ol[i]) head_to[who(3'(i), me)] <= g_c[i][47:24]; else e_bell <= 1'b1;
          end
        end
        gs <= 2'd0;
      end
    endcase
  end

  // ================================================================ ASK: the addresses
  typedef enum logic [1:0] {C_CHOOSE, C_OPEN, C_SPAN, C_ISSUE} c_state_t;
  c_state_t      cs;
  logic [8:0]    ep_now, ep_req;           // generation: `ep_now` changes when a message is not good, `ep_req` catches up with it
  logic [8:0]    wants;
  logic [8:0][23:0] req;                   // the next line to ask for
  logic [3:0]    c_p, rr_read;
  logic [23:0]   c_pos;
  logic [15:0]   c_rest;                  // lines of the span still to ask for: the span ends at the end of a message
  logic [63:0]   c_base;
  logic [6:0]    c_len;
  logic [BB:0]   w, r;                     // places reserved, places freed
  wire [BB:0]    free_places = (BB+1)'(1 << BB) - (w - r);
  logic          id_v;
  logic [4:0]    id;
  localparam int LQ = 5;
  localparam int BQ = 4 + 1 + 5 + 7 + 16;  // {from whom, generation, ID, lines, rest of the span}
  logic [BQ-1:0] qf [0:(1<<LQ)-1];         // the reads in the order of the places: at most NID
  logic [LQ:0]   qw, qr;
  wire           ar_ok = !m_arvalid || m_arready;
  logic          line_turn;                 // after a poll it is the turn of the lines, if there are any: a shell that takes few reads does not stop them
  wire           line_can = cs == C_ISSUE && ep_req[c_p] == ep_now[c_p] && id_v && free_places >= (BB+1)'(c_len);
  wire           poll_goes = !clear && ar_ok && poll_now && poll_n != 4'(NPOLL) && !(line_can && line_turn);     // with poll_n < 8 an ID is free
  wire           line_goes = !clear && ar_ok && !poll_goes && line_can;
  wire [6:0]     al_4k = 7'd64 - {1'b0, c_pos[5:0]};
  logic          free_v;                 // CHECK is done with this ID
  logic [4:0]    free_t;
  logic [5:0]    outstanding;
  always_ff @(posedge clk) begin
    if (rst) begin m_arvalid <= 1'b0; outstanding <= '0; end
    else begin
      if (m_arready) m_arvalid <= 1'b0;
      outstanding <= outstanding + 6'(poll_goes || line_goes) - 6'(m_rvalid && m_rlast);
      if (poll_goes) begin m_arvalid <= 1'b1; m_araddr <= my_bell; m_arlen <= 8'd0; m_arid <= 5'(NID) + 5'(poll_id); end
      if (line_goes) begin
        m_arvalid <= 1'b1; m_arlen <= {1'b0, c_len} - 8'd1; m_arid <= id;
        m_araddr <= c_base | {34'd0, c_pos & (ring_size - 24'd1), 6'd0};
      end
    end
    if (clear || line_goes) line_turn <= 1'b0; else if (poll_goes) line_turn <= 1'b1;
    // polls
    if (clear) begin poll_busy <= '0; poll_n <= '0; poll_count <= '0; poll_now <= 1'b1; end
    else begin
      if (poll_count + 16'd1 >= cadence) begin poll_count <= '0; poll_now <= 1'b1; end
      else begin poll_count <= poll_count + 16'd1; if (poll_goes) poll_now <= 1'b0; end
      if (poll_goes) poll_busy[poll_id] <= 1'b1;
      if (poll_arrives) poll_busy[r1_t[2:0]] <= 1'b0;
      poll_n <= poll_n + 4'(poll_goes) - 4'(gs == 2'd0 && sw != sr);
    end
    // lines
    id_v <= 1'b0;
    for (int i = NID-1; i >= 0; i--) if (!busy[i]) begin id <= 5'(i); id_v <= 1'b1; end
    for (int p = 0; p < 9; p++) wants[p] <= active[p] && (ep_req[p] != ep_now[p] || req[p] != tail[p]);
    if (clear) begin
      cs <= C_CHOOSE; wants <= '0; rr_read <= '0; w <= '0; qw <= '0; busy <= '0; ep_req <= '0; id_v <= 1'b0;
      for (int p = 0; p < 9; p++) req[p] <= POS0;
      t_arrived <= '0; t_done <= '0;
    end else begin
      if (line_v) t_arrived[r1_t] <= t_arrived[r1_t] + 7'd1;
      if (r4_v) t_done[r4_t] <= t_done[r4_t] + 7'd1;
      if (free_v) busy[free_t] <= 1'b0;
      case (cs)
        C_CHOOSE: if (wants != 0) begin c_p <= round_robin(wants, rr_read); cs <= C_OPEN; end
        C_OPEN: begin
          rr_read <= c_p == 4'd8 ? 4'd0 : c_p + 4'd1;
          c_base <= ring[c_p]; c_pos <= req[c_p]; c_rest <= 16'(tail[c_p] - req[c_p]);
          cs <= C_SPAN;
          if (ep_req[c_p] != ep_now[c_p]) begin                 // start again from the message that was not good
            ep_req[c_p] <= ep_now[c_p]; req[c_p] <= head_from[c_p]; cs <= C_OPEN; rr_read <= rr_read;
          end
        end
        C_SPAN: begin
          c_len <= c_rest > 16'(al_4k) ? al_4k : c_rest[6:0];
          cs <= c_rest == 0 ? C_CHOOSE : C_ISSUE;
        end
        default:
          if (ep_req[c_p] != ep_now[c_p]) cs <= C_CHOOSE;       // the rest of the span would be discarded
          else if (line_goes) begin
            busy[id] <= 1'b1; t_base[id] <= w[BB-1:0]; t_pos[id] <= c_pos; t_p[id] <= c_p; t_arrived[id] <= '0; t_done[id] <= '0;
            qf[qw[LQ-1:0]] <= {c_p, ep_req[c_p], id, c_len, c_rest}; qw <= qw + 1'b1;
            w <= w + (BB+1)'(c_len);
            c_pos <= c_pos + 24'(c_len); req[c_p] <= c_pos + 24'(c_len); c_rest <= c_rest - 16'(c_len);
            cs <= C_SPAN;
          end
      endcase
    end
  end

  // ================================================================ CHECK
  // the summaries are read, one line per cycle, as soon as they are there
  logic          q_v;
  logic [3:0]    q_p;
  logic          q_ep;
  logic [4:0]    q_t;
  logic [6:0]    q_len, q_i;
  logic [15:0]   q_rest;
  logic [BB-1:0] q_a;
  logic          k_en;                     // the check can take a line
  wire           q_c = q_v && k_en && t_done[q_t] > q_i;
  wire           q_last = q_i + 7'd1 == q_len;
  logic          k_v, k_ep, k_last;
  logic [3:0]    k_p;
  logic [15:0]   k_rest;                  // lines of the span from this one on
  logic [BR-1:0] k_q;
  always_ff @(posedge clk) begin
    free_v <= !clear && q_c && q_last; free_t <= q_t;
    if (k_en) begin
      k_v <= q_c; k_ep <= q_ep; k_p <= q_p; k_last <= q_last; k_rest <= q_rest;
      k_q <= summary_m[q_a];
    end
    if (q_c) begin q_i <= q_i + 7'd1; q_a <= q_a + 1'b1; q_rest <= q_rest - 16'd1; end
    if (!q_v || (q_c && q_last)) begin
      q_v <= qw != qr;
      {q_p, q_ep, q_t, q_len, q_rest} <= qf[qr[LQ-1:0]]; q_i <= '0;
      if (qw != qr) qr <= qr + 1'b1;
    end
    if (clear) begin q_v <= 1'b0; qr <= '0; q_a <= '0; k_v <= 1'b0; end
  end

  wire [7:0]  k_n = k_q[73:66];
  wire        k_ok = k_q[65], k_err = k_q[64];
  wire [31:0] k_c = k_q[63:32], k_b = k_q[31:0];
  logic       midway, spoiled, verify;    // halfway through a message; it has a line with an error; all the lines seen: does the CRC match?
  logic       v_last;                    // the last line of the message is also the last one of the read
  logic [3:0] v_p;
  logic [7:0] m_n, m_rest;
  logic [31:0] m_s, m_u;                   // CRC register; what it must be after one more step
  logic [BB:0] pend;                       // lines looked at and not yet handed to DELIVER
  localparam int LC = 4;
  logic [BB+1:0] cf [0:(1<<LC)-1];         // {to be discarded, lines}
  logic [LC:0]   cw, cr;
  wire           cf_room = (cw - cr) < (LC+1)'((1 << LC) - 2);
  wire           v_good = !spoiled && crc_advance(m_s) == m_u;
  wire           k_old = k_ep != ep_now[k_p];
  wire           k_header_bad = !k_ok || k_err || 16'(k_n) + 16'd1 > k_rest;
  assign k_en = !verify && cf_room;
  logic [8:0]    moves_on, falls;             // the participant has a good message; one to be read again
  always_ff @(posedge clk) begin
    n_message <= 1'b0; n_reread <= 1'b0; moves_on <= '0; falls <= '0;
    if (clear) begin
      midway <= 1'b0; verify <= 1'b0; pend <= '0; cw <= '0; ep_now <= '0;
      for (int p = 0; p < 9; p++) head_from[p] <= POS0;
    end else if (verify) begin
      verify <= 1'b0;
      if (v_good) begin
        cf[cw[LC-1:0]] <= {1'b0, pend}; cw <= cw + 1'b1; pend <= '0;
        head_from[v_p] <= head_from[v_p] + 24'(m_n) + 24'd1;
        n_message <= 1'b1; moves_on[v_p] <= 1'b1;
      end else begin
        ep_now[v_p] <= !ep_now[v_p]; n_reread <= 1'b1; falls[v_p] <= 1'b1;
        if (v_last) begin cf[cw[LC-1:0]] <= {1'b1, pend}; cw <= cw + 1'b1; pend <= '0; end
      end
    end else if (k_v && k_en) begin
      pend <= pend + 1'b1;
      v_p <= k_p; v_last <= k_last;
      if (!k_old && midway) begin
        m_s <= crc_advance(m_s) ^ k_b; m_rest <= m_rest - 8'd1; spoiled <= spoiled || k_err;
        if (m_rest == 8'd1) begin verify <= 1'b1; midway <= 1'b0; end
      end else if (!k_old && !k_header_bad) begin
        m_s <= 32'hFFFF_FFFF; m_u <= k_b ^ crc_field(k_c) ^ ~k_c; m_n <= k_n; m_rest <= k_n; spoiled <= 1'b0;
        midway <= k_n != 0; verify <= k_n == 0;
      end else begin                       // to be discarded: an old read, or a header that is not good
        if (!k_old) begin ep_now[k_p] <= !ep_now[k_p]; n_reread <= 1'b1; falls[k_p] <= 1'b1; end
        if (k_last) begin cf[cw[LC-1:0]] <= {1'b1, pend + 1'b1}; cw <= cw + 1'b1; pend <= '0; end
      end
    end
  end

  // error 6: a participant that has been reading again for too long without moving on
  logic [BS-1:0]   timer;
  logic [8:0][1:0] how_long;
  logic [8:0]      rereading;
  always_ff @(posedge clk) begin
    e_stuck <= 1'b0;
    if (clear) begin timer <= '0; how_long <= '0; rereading <= '0; end
    else begin
      timer <= timer + 1'b1;
      for (int p = 0; p < 9; p++)
        if (moves_on[p]) begin rereading[p] <= 1'b0; how_long[p] <= '0; end
        else begin
          if (falls[p]) rereading[p] <= 1'b1;
          if (timer == '1 && rereading[p]) begin
            if (how_long[p] == 2'd2) e_stuck <= 1'b1; else how_long[p] <= how_long[p] + 2'd1;
          end
        end
    end
  end

  // ================================================================ DELIVER: header, then the lines, one per cycle
  logic          d_v, d_header;
  logic [BB:0]   d_rest;
  logic          x_v, x_header;             // the line read from the buffer
  logic [511:0]  x_q;
  logic [15:0]   h_lot, h_run;
  logic [31:0]   h_k;
  logic [7:0]    h_n, h_line;
  logic [15:0][15:0] cr_l;                 // credits to give to the machine
  logic [4:0]    cr_n;
  wire           x_stalled = x_v && (x_header ? x_q[140:136] != 0 && cr_n != 0 : o_v && !o_ready);
  wire           moves = !x_stalled;
  wire           d_reads = d_v && moves;
  wire [BB+1:0]  ct = cf[cr[LC-1:0]];
  assign cred_v = cr_n != 0;
  assign cred_lotto = cr_l[0];
  always_ff @(posedge clk) begin
    n_line <= !clear && x_v && !x_header && moves;
    if (moves) x_q <= buf_m[r[BB-1:0]];
    if (clear) begin
      d_v <= 1'b0; x_v <= 1'b0; o_v <= 1'b0; r <= '0; cr <= '0; cr_n <= '0;
    end else begin
      if (o_ready) o_v <= 1'b0;
      if (cred_v && cred_pronto) begin cr_n <= cr_n - 5'd1; cr_l <= {16'd0, cr_l[15:1]}; end
      if (moves) begin
        x_v <= d_v; x_header <= d_header;
        if (x_v && x_header) begin
          h_lot <= x_q[79:64]; h_run <= x_q[95:80]; h_k <= x_q[127:96]; h_n <= x_q[135:128]; h_line <= '0;
          if (x_q[140:136] != 0) begin cr_n <= x_q[140:136]; cr_l <= x_q[511:256]; end
        end else if (x_v) begin
          o_v <= 1'b1; o_lot <= h_lot; o_run <= h_run; o_k <= h_k; o_line <= h_line; o_last <= h_line + 8'd1 == h_n;
          o_d <= x_q; h_line <= h_line + 8'd1;
        end
      end
      if (d_reads) begin d_header <= 1'b0; d_rest <= d_rest - 1'b1; r <= r + 1'b1; end
      if (!d_v || (d_reads && d_rest == 1)) begin
        d_v <= 1'b0;
        if (cw != cr) begin
          cr <= cr + 1'b1;
          if (!ct[BB+1]) begin d_v <= 1'b1; d_header <= 1'b1; d_rest <= ct[BB:0]; end
          else r <= r + (BB+1)'(d_reads) + ct[BB:0];           // lines to be discarded
        end
      end
    end
  end

  assign quiet = !on && !m_arvalid && outstanding == 0;
endmodule
