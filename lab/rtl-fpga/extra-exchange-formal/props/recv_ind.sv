// fnxs_receive, original file: proof by induction. The harness looks inside the module (names dut.*) to say what is true in every reachable
// state (i_* properties); what matters to the outside is in the a_* properties.
// The proof does not say anything about what the memory holds: every line read can come back with any content (old, wrong, half written), any order
// between reads, any delay. What is proved is that ONLY lines which pass the checks of the contract come out, all of them, once, in order.
// Environment: SCAMBIO.md: ring of 2^9-2^15 lines, any participants, tail_to moves on as the sender does.
`ifndef BB
`define BB 9
`endif
`ifndef NID
`define NID 24
`endif
module recv_ind (
  input logic clk, rst, on, o_ready, cred_pronto, m_arready, m_rvalid, m_rlast, pick0, pick1,
  input logic [4:0] m_rid, input logic [511:0] m_rdata, input logic [1:0] m_rresp, input logic [8:0][23:0] tail_to,
  input logic [2:0] me, input logic [3:0] ring_a, wp, input logic [15:0] session, cadence, input logic [8:0] active, input logic [37:0] high,
  input logic [5:0] sel0, sel1, input logic [23:0] never_t, never_h, input logic [3:0] ci
);
  localparam int BB = `BB, NID = `NID;
  logic [8:0][63:0] ring; logic [63:0] my_bell;
  always_comb begin for (int p = 0; p < 9; p++) ring[p] = {high, 4'(p), 22'd0}; my_bell = {high, 4'd15, 22'd0}; end
  logic quiet, o_v, o_last, cred_v, e_rresp, e_bell, e_stuck, n_message, n_line, n_reread, m_arvalid;
  logic [8:0][23:0] head_to, head_from; logic [15:0] o_lot, o_run, cred_lotto; logic [31:0] o_k; logic [7:0] o_line, m_arlen; logic [511:0] o_d;
  logic [63:0] m_araddr; logic [4:0] m_arid;
  fnxs_receive #(.BB(BB), .NID(NID)) dut (.*);

  // ================================================================ environment
  logic started = 1'b0, p_on, p_quiet;
  always_ff @(posedge clk) begin started <= 1'b1; p_on <= on && !rst; p_quiet <= quiet; end
  logic [2:0] me_q; logic [3:0] ring_q, wp_q, ci_q; logic [15:0] ses_q, cad_q; logic [8:0] act_q; logic [37:0] high_q; logic [23:0] nt_q, nh_q;
  always_ff @(posedge clk) begin me_q <= me; ring_q <= ring_a; wp_q <= wp; ses_q <= session; cad_q <= cadence; act_q <= active; high_q <= high; nt_q <= never_t; nh_q <= never_h; ci_q <= ci; end
  always_comb begin
    if (started) assume (me == me_q && ring_a == ring_q && wp == wp_q && session == ses_q && active == act_q && high == high_q && never_t == nt_q && never_h == nh_q && ci == ci_q);
    assume (rst == !started);
    assume (ring_a >= 4'd9 && ring_a <= 4'd15);
    assume (!active[me] && wp < 4'd9 && active[wp] && never_t != 0 && never_h != 0);
    if (!started) assume (!on);
    if (started && on && !p_on) assume (p_quiet);
  end
  wire [23:0] ring_size = 24'd1 << ring_a;

  // ================================================================ the memory of the host, as AXI4 reads see it: one entry per ID
  // rem: beats still to come of a read whose address has been taken; got: beats already come
  logic [31:0][6:0] rem, got; logic was_ar; logic [63:0] was_a; logic [7:0] was_l; logic [4:0] was_id;
  wire taken = m_arvalid && m_arready, raise = m_arvalid && !was_ar;
  logic [5:0] n_open;
  always_ff @(posedge clk) begin
    was_ar <= !rst && m_arvalid && !m_arready; was_a <= m_araddr; was_l <= m_arlen; was_id <= m_arid;
    if (rst) begin rem <= '0; got <= '0; end
    else begin
      if (m_rvalid) begin rem[m_rid] <= rem[m_rid] - 7'd1; got[m_rid] <= got[m_rid] + 7'd1; end
      if (taken) begin rem[m_arid] <= m_arlen[6:0] + 7'd1; got[m_arid] <= '0; end
    end
  end
  always_comb begin
    if (m_rvalid) assume (started && rem[m_rid] != 0 && m_rlast == (rem[m_rid] == 7'd1));
    n_open = '0; for (int i = 0; i < 32; i++) n_open = n_open + 6'(rem[i] != 0);
  end
  logic [BB:0] ak;                             // absolute place of the next line to check
  always_comb if (started) begin
    i_out: assert (dut.outstanding == n_open + 6'(m_arvalid));
    i_was: assert (!was_ar || (m_arvalid && m_araddr == was_a && m_arlen == was_l && m_arid == was_id));
    if (m_arvalid) i_arfree: assert (rem[m_arid] == 0 && m_arlen <= 8'd63);
    if (!p_on) i_clear: assert (dut.qw == 0 && dut.qr == 0 && dut.w == 0 && dut.r == 0 && dut.busy == 0 && dut.poll_busy == 0 && dut.poll_n == 0 && dut.sw == 0 && dut.sr == 0 && dut.gs == 0
                         && !dut.r1_v && !dut.r2_v && !dut.r3_v && !dut.r4_v && !dut.q_v && dut.q_a == 0 && ak == 0 && !dut.k_v && !dut.free_v && dut.cs == 0 && dut.ep_req == 0 && dut.ep_now == 0 && !dut.id_v
                         && !dut.midway && !dut.verify && dut.pend == 0 && dut.cw == 0 && dut.cr == 0 && !dut.d_v && !dut.x_v && !o_v && !cred_v && dut.cr_n == 0
                         && dut.req == 0 && dut.tail == 0 && head_to == 0 && head_from == 0 && dut.wants == 0 && dut.t_arrived == 0 && dut.t_done == 0);
    if (!p_on && p_quiet) i_empty: assert (n_open == 0 && !m_arvalid);
    // what the shell sees
    a_ar_stable: assert (!was_ar || (m_arvalid && m_araddr == was_a && m_arlen == was_l && m_arid == was_id));
    if (m_arvalid) a_ar_id: assert (rem[m_arid] == 0);                                      // never two reads in flight with one ID
    a_ar_limit: assert (n_open + 6'(m_arvalid) <= 6'd32);
    if (quiet) a_quiet: assert (!m_arvalid && n_open == 0 && !on);
    if (p_quiet && !on && !p_on) a_quiet_stays: assert (quiet);
    if (raise) begin
      a_ar_on: assert (p_on);
      if (m_araddr[25:22] == 4'd15) a_ar_poll: assert (m_araddr == my_bell && m_arlen == 0 && m_arid >= 5'(NID));
      else begin
        a_ar_known: assert (m_araddr[63:26] == high && m_araddr[25:22] < 4'd9 && active[m_araddr[25:22]] && m_arid < 5'(NID) && m_araddr[5:0] == 0 && m_araddr[21] == 0);
        a_ar_ring: assert (24'(m_araddr[20:6]) + 24'(m_arlen) + 24'd1 <= ring_size);
        a_ar_4k: assert (7'(m_araddr[11:6]) + 7'(m_arlen[5:0]) + 7'd1 <= 7'd64 && m_arlen < 8'd64);
      end
    end
  end

  // ================================================================ reads of lines, one entry per ID
  logic [31:0][BB:0] base; logic [31:0][6:0] len;     // absolute place of the first line; lines
  logic [31:0][5:0] where;                            // slot of the queue 0-31, 32: the one being checked, 33: just finished
  always_ff @(posedge clk) begin
    if (dut.clear) ak <= '0; else if (dut.q_c) ak <= ak + 1'b1;
    if (dut.line_goes) begin base[dut.id] <= dut.w; len[dut.id] <= dut.c_len; where[dut.id] <= {1'b0, dut.qw[4:0]}; end
    if (!dut.clear && dut.q_c && dut.q_last) where[dut.q_t] <= 6'd33;
    if (!dut.clear && (!dut.q_v || (dut.q_c && dut.q_last)) && dut.qw != dut.qr) where[qid(dut.qr[4:0])] <= 6'd32;
  end
  function automatic logic [4:0] qid(input logic [4:0] s); qid = dut.qf[s][27:23]; endfunction
  wire [5:0] qn = dut.qw - dut.qr;
  (* keep *) wire [4:0] case_q1 = qid(dut.qr[4:0]);         // the first read of the queue: some proofs go case by case over it (ind.py, `cases`)
  wire [6:0] q_left = dut.q_len - dut.q_i;
  logic [5:0] n_busy;
  always_comb begin n_busy = '0; for (int i = 0; i < NID; i++) n_busy = n_busy + 6'(dut.busy[i]); end
  wire [BB:0] occ = dut.w - ak;                       // places given and not yet checked
  logic [BB:0] bs [1:NID+1];                         // first place of every read of the queue (see below)
  for (genvar i = 0; i < NID; i++) begin : id
    wire b = dut.busy[i];
    wire ar = m_arvalid && m_arid == 5'(i);
    wire in1 = dut.r1_v && !dut.r1_poll && dut.r1_t == 5'(i), in2 = dut.r2_v && dut.r2_t == 5'(i), in3 = dut.r3_v && dut.r3_t == 5'(i), in4 = dut.r4_v && dut.r4_t == 5'(i);
    wire [6:0] arr = dut.t_arrived[i];
    wire [BB:0] bk = dut.w - base[i];
    always_comb if (started && p_on) begin
      if (rem[i] != 0 || ar) i_busy: assert (b && where[i] != 6'd33);
      if (b) begin
        i_len: assert (len[i] != 0 && len[i] <= 7'd64 && dut.t_base[i] == base[i][BB-1:0] && (ar ? m_arlen == 8'(len[i]) - 8'd1 && arr == 0 : got[i] + rem[i] == len[i] && got[i] <= len[i]));
        i_arr: assert (8'(arr) + 8'(in1) == (ar ? 8'd0 : 8'(got[i])) && 8'(dut.t_done[i]) + 8'(in2) + 8'(in3) + 8'(in4) == 8'(arr));
        i_where: assert (where[i] < 6'd32 ? 5'(where[i][4:0] - dut.qr[4:0]) < qn && qid(where[i][4:0]) == 5'(i) : where[i] == 6'd32 ? dut.q_v && dut.q_t == 5'(i) : where[i] == 6'd33 && dut.free_v && dut.free_t == 5'(i));
        i_fin: assert (where[i] != 6'd33 || (arr == len[i] && dut.t_done[i] == len[i]));
        i_bk: assert (bk <= (BB+1)'((1 << BB) + 64) && bk >= (BB+1)'(len[i]));
        if (where[i] < 6'd32) i_first: assert (bk <= dut.w - bs[1]);                 // not before the first read of the queue
        if (where[i] == 6'd33) i_done: assert (base[i] + (BB+1)'(len[i]) == ak);
        if (arr != len[i]) i_bk2: assert (bk - (BB+1)'(arr) <= occ);
        if (8'(dut.t_done[i]) + 8'(in4) != 8'(len[i])) i_bk3: assert (bk - (BB+1)'(dut.t_done[i]) - (BB+1)'(in4) <= occ);      // the same for the lines whose summary is not there yet
      end else i_none: assert (!in1 && !in2 && !in3 && !in4);
    end
    for (genvar u = 0; u < i; u++) begin : pair        // the places of two reads do not overlap
      wire [BB:0] bu = dut.w - base[u];
      always_comb if (started && b && dut.busy[u]) i_pair: assert (bk >= bu + (BB+1)'(len[i]) || bu >= bk + (BB+1)'(len[u]));
    end
  end
  // the queue of the reads, in the order of the places: element 0 is the one being checked, 1-NID those of `qf`, M what ASK is about to ask for
  typedef struct packed { logic v; logic [3:0] p; logic ep; logic [23:0] pos; logic [15:0] rest; } next_t;
  localparam int M = NID + 1;                    // at most NID reads are in the queue
  logic [NID:0] live; next_t S [0:NID]; logic [6:0] sl [0:NID]; next_t N [0:M]; logic [8:0] cur_later [0:M];
  function automatic logic is_active(input logic [3:0] p); is_active = p < 4'd9 && active[p]; endfunction
  assign live[0] = dut.q_v, sl[0] = q_left;
  assign S[0] = {1'b1, dut.q_p, dut.q_ep, dut.t_pos[dut.q_t] + 24'(dut.q_i), dut.q_rest};
  wire asking = dut.cs == 2'd2 || dut.cs == 2'd3;
  assign N[M] = {asking && dut.c_rest != 0, dut.c_p, dut.ep_req[dut.c_p], dut.c_pos, dut.c_rest};
  assign bs[M] = dut.w;
  for (genvar s = 1; s <= NID; s++) begin : qs
    wire [4:0] a = dut.qr[4:0] + 5'(s - 1);
    assign live[s] = 6'(s - 1) < qn;
    assign sl[s] = dut.qf[a][22:16];
    assign bs[s] = live[s] ? base[qid(a)] : dut.w;
    assign S[s] = {1'b1, dut.qf[a][32:29], dut.qf[a][28], dut.t_pos[qid(a)], dut.qf[a][15:0]};
    always_comb if (started && live[s]) begin
      i_qid: assert (qid(a) < 5'(NID) && dut.busy[qid(a)] && where[qid(a)] == {1'b0, a} && sl[s] == len[qid(a)] && dut.t_p[qid(a)] == S[s].p);
      i_base: assert (bs[s] + (BB+1)'(sl[s]) == bs[s+1] && sl[s] != 0 && sl[s] <= 7'd64);
    end
  end
  function automatic logic stale(input next_t n); stale = n.ep != dut.ep_now[n.p]; endfunction
  for (genvar s = 0; s <= NID; s++) begin : ch
    assign N[s] = live[s] ? S[s] : N[s+1];
    // reads later in the queue of the same participant are current as soon as one is
    assign cur_later[s+1] = cur_later[s] | (live[s] && !stale(S[s]) ? 9'd1 << S[s].p : 9'd0);
    always_comb if (started && live[s]) begin
      i_seg: assert (is_active(S[s].p) && 16'(sl[s]) <= S[s].rest);
      i_stale: assert (!stale(S[s]) || !cur_later[s][S[s].p]);
      i_req: assert (dut.ep_req[S[s].p] == dut.ep_now[S[s].p] || stale(S[s]));
      if (S[s].rest != 16'(sl[s]) && !stale(S[s])) i_cont: assert (N[s+1].v && N[s+1].p == S[s].p && N[s+1].ep == S[s].ep && N[s+1].pos == S[s].pos + 24'(sl[s]) && N[s+1].rest == S[s].rest - 16'(sl[s]));
    end
  end
  logic [23:0] k_pos; logic [6:0] k_i;
  wire next_t K = {1'b1, dut.k_p, dut.k_ep, k_pos, dut.k_rest};
  always_ff @(posedge clk) if (dut.k_en) begin k_pos <= dut.t_pos[dut.q_t] + 24'(dut.q_i); k_i <= dut.q_i; end
  wire [8:0] cur_m = dut.midway || dut.verify ? 9'd1 << dut.v_p : 9'd0;
  assign cur_later[0] = cur_m | (dut.k_v && !stale(K) ? 9'd1 << dut.k_p : 9'd0);
  wire next_t NK = dut.k_v ? K : N[0];
  wire [7:0] m_seen = dut.m_n - dut.m_rest;            // lines of the message seen after the header
  always_comb if (started && p_on) begin
    i_qn: assert (qn <= 6'(NID) && n_busy == qn + 6'(dut.q_v) + 6'(dut.free_v));
    if (dut.free_v) i_free: assert (dut.free_t < 5'(NID) && dut.busy[dut.free_t] && where[dut.free_t] == 6'd33);
    if (dut.q_v) i_q: assert (dut.q_t < 5'(NID) && dut.busy[dut.q_t] && where[dut.q_t] == 6'd32 && dut.q_len == len[dut.q_t] && dut.q_i < dut.q_len && dut.t_p[dut.q_t] == dut.q_p
                              && base[dut.q_t] + (BB+1)'(dut.q_i) == ak && dut.q_i <= dut.t_done[dut.q_t]);
    i_ak: assert (dut.q_a == ak[BB-1:0] && ak + (BB+1)'(dut.q_v ? q_left : 7'd0) == bs[1] && occ <= (BB+1)'(1 << BB) && (BB+1)'(dut.w - bs[1]) <= occ && (!dut.q_v || (BB+1)'(dut.w - bs[1]) < occ));
    i_id: assert (!dut.id_v || (dut.id < 5'(NID) && (dut.cs != 2'd3 || !dut.busy[dut.id])));
    i_wr: assert (dut.w - dut.r <= (BB+1)'(1 << BB));
    if (dut.cs != 2'd0) i_cp: assert (is_active(dut.c_p));
    if (asking) i_cb: assert (dut.c_base == ring[dut.c_p]);
    if (dut.cs == 2'd3) i_cl: assert (dut.c_len != 0 && dut.c_len <= 7'd64 - 7'(dut.c_pos[5:0]) && 16'(dut.c_len) <= dut.c_rest);
    i_wants: assert ((dut.wants & ~active) == 0);
    if (dut.k_v) begin
      i_k: assert (is_active(dut.k_p) && dut.k_rest != 0 && k_i <= 7'd63 && dut.ep_now[dut.k_p] == dut.k_ep || dut.k_rest != 0 && is_active(dut.k_p));
      i_kreq: assert (dut.ep_req[dut.k_p] == dut.ep_now[dut.k_p] || stale(K));
      i_kstale: assert (!stale(K) || !cur_m[dut.k_p]);
      if (dut.k_last) i_klast: assert (!dut.q_v || dut.q_i == 0);
      else i_kmid: assert (dut.q_v && dut.q_i != 0 && dut.q_p == dut.k_p && dut.q_ep == dut.k_ep && dut.q_rest == dut.k_rest - 16'd1);
      if (!stale(K) && dut.k_rest != 16'd1) i_kcont: assert (N[0].v && N[0].p == dut.k_p && N[0].ep == dut.k_ep && N[0].pos == k_pos + 24'd1 && N[0].rest == dut.k_rest - 16'd1);
    end
    // a message: its next line is the next one to be checked
    i_mv: assert (!(dut.midway && dut.verify));
    if (dut.midway || dut.verify) i_mp: assert (is_active(dut.v_p) && dut.ep_req[dut.v_p] == dut.ep_now[dut.v_p] && dut.pend == (BB+1)'(m_seen) + 1'b1 && m_seen <= dut.m_n);
    if (dut.verify) i_ver: assert (dut.m_rest == 0);
    if (dut.midway) i_mid: assert (dut.m_rest != 0 && NK.v && NK.p == dut.v_p && !stale(NK) && NK.rest >= 16'(dut.m_rest));
    // between two messages `pend` counts only lines to be discarded, of a read not finished
    if (!dut.midway && !dut.verify && dut.pend != 0) i_pend: assert (dut.k_v ? stale(K) : dut.q_v && dut.q_i != 0 && stale(S[0]));
    if (dut.verify && !dut.v_last) i_vlast: assert (dut.k_v ? dut.k_p == dut.v_p && dut.k_ep == dut.ep_now[dut.v_p] : dut.q_v && dut.q_i != 0 && dut.q_p == dut.v_p && dut.q_ep == dut.ep_now[dut.v_p]);
  end

  // ================================================================ positions of `wp`: from the head to the tail, nothing skipped
  wire [23:0] pn [0:M];
  assign pn[M] = dut.req[wp];
  for (genvar s = 0; s <= NID; s++) begin : po
    wire here = live[s] && S[s].p == wp && !stale(S[s]);
    assign pn[s] = here ? S[s].pos : pn[s+1];
    always_comb if (started && here) i_pn: assert (S[s].pos + 24'(sl[s]) == pn[s+1]);
  end
  wire kh = dut.k_v && dut.k_p == wp && !stale(K);
  wire up = dut.ep_req[wp] == dut.ep_now[wp];           // the reads have started again from the head
  wire [23:0] told = dut.tail[wp] - head_from[wp];
  always_comb if (started && p_on) begin
    if (kh) i_pk: assert (k_pos + 24'd1 == pn[0]);
    if (up) i_ph: assert ((kh ? k_pos : pn[0]) == head_from[wp] + ((dut.midway || dut.verify) && dut.v_p == wp ? 24'(dut.pend) : 24'd0));
    i_told: assert (told <= ring_size);
    if (up) i_reqt: assert (dut.req[wp] - head_from[wp] <= told);
    if (up && asking && dut.c_p == wp) i_cpos: assert (dut.c_pos == dut.req[wp] && 24'(dut.c_rest) <= dut.tail[wp] - dut.req[wp]);
  end
  // the bells: whatever comes from the memory
  logic [8:0][23:0] tt_q; logic [23:0] ht_q, hf_q; logic was_on;
  always_ff @(posedge clk) begin tt_q <= tail_to; ht_q <= head_to[wp]; hf_q <= head_from[wp]; was_on <= p_on; end
  // the slot of wp in the line of the bells
  wire [2:0] ws = wp == 4'd8 ? me : wp[2:0];
  function automatic logic fair(input logic [511:0] d);         // this line does not hold the two values that "never come"
    fair = d[{ws, 6'd48} +: 16] != session || (d[{ws, 6'd0} +: 24] != never_t && d[{ws, 6'd24} +: 24] != never_h); endfunction
  always_comb begin
    if (!p_on) assume (tail_to[wp] == 0);
    // proved for fnxs_send (a_tail_step, a_tail_room). The room is said with the head of the cycle BEFORE, never with the one of now: an assumption on what this
    // module puts out now would hide a wrong head (the fault "head-to" found this). In send_ind.sv `head_to` is free to stay where it was, so a_tail_room gives exactly this
    else assume (tail_to[wp] - tt_q[wp] <= 24'd256 && tail_to[wp] - ht_q <= ring_size);
    if (m_rvalid && m_rid >= 5'(NID) && m_rresp == 0) assume (fair(m_rdata));
  end
  wire [63:0] g_w = dut.g_c[ws];
  always_comb if (started && p_on) begin
    if (dut.r1_v && dut.r1_poll && !dut.r1_err) i_fair1: assert (fair(dut.r1_d));
    if (dut.gs != 0) i_fair2: assert (g_w == 0 || g_w[63:48] != session || (g_w[23:0] != never_t && g_w[47:24] != never_h));
    i_fair3: assert (dut.tail[wp] != never_t && head_to[wp] != never_h);
    if (dut.gs == 2'd2) i_g: assert (dut.g_val[ws] == (g_w[63:48] == session && g_w != 0) && dut.g_dc[ws] == g_w[23:0] - dut.tail[wp] && dut.g_dl[ws] == g_w[47:24] - head_to[wp]
                                    && head_from[wp] - (g_w[23:0] - dut.g_oc[ws]) <= 24'd256 && head_from[wp] - (g_w[23:0] - dut.g_oc[ws]) + told <= ring_size
                                    && dut.g_ol[ws] <= tail_to[wp] - head_to[wp] && dut.g_ol[ws] <= ring_size);
    i_gs: assert (dut.gs != 2'd3);
    i_room: assert (tail_to[wp] - head_to[wp] <= ring_size);
    // what the outside sees. `never_t`, `never_h` are any two values: so the tail and the head are only values which some bell of wp really carried
    a_tail_true: assert (dut.tail[wp] != never_t);
    a_head_to_true: assert (head_to[wp] != never_h);
    if (was_on) a_head_to: assert (head_to[wp] - ht_q <= tail_to[wp] - ht_q);           // moves only forward, never beyond what I wrote
    if (raise && m_araddr[25:22] == wp) a_ar_place: assert (24'(m_araddr[20:6]) == ((dut.req[wp] - 24'(m_arlen) - 24'd1) & (ring_size - 24'd1)) || !up);
    if (raise && m_araddr[25:22] == wp) a_ar_told: assert (!up || dut.tail[wp] - dut.req[wp] <= ring_size);       // only lines a bell has told
    if (was_on && head_from[wp] != hf_q) a_head_from: assert (head_from[wp] - hf_q >= 24'd1 && head_from[wp] - hf_q <= 24'd256 && n_message);
  end
  for (genvar i = 0; i < 8; i++) begin : sfair
    wire [2:0] a = 3'(i) - dut.sr[2:0];
    always_comb if (started && p_on && 4'(a) < dut.sw - dut.sr) i_fairq: assert (dut.sf[i] == 0 || fair(dut.sf[i]));
  end
  // polls: the queue of the answers never overflows, an ID is free when one leaves
  logic [3:0] n_pb;
  always_comb begin n_pb = '0; for (int i = 0; i < 8; i++) n_pb = n_pb + 4'(dut.poll_busy[i]); end
  always_comb if (started && p_on) i_polls: assert (5'(dut.poll_n) == 5'(n_pb) + 5'(4'(dut.sw - dut.sr)) && dut.poll_n <= 4'd8);
  for (genvar i = 0; i < 8; i++) begin : pb
    wire [4:0] t = 5'(NID) + 5'(i);
    // the module clears poll_busy with the 3 low bits of the ID: right when NID is a multiple of 8
    always_comb if (started && p_on) i_pb: assert (dut.poll_busy[t[2:0]] == ((m_arvalid && m_arid == t) || rem[t] != 0 || (dut.r1_v && dut.r1_t == t)));
    always_comb if (started) i_pbl: assert ((rem[t] <= 7'd1) && (!(m_arvalid && m_arid == t) || (m_arlen == 0 && m_araddr == my_bell)));
    always_comb if (started && p_on) i_pb1: assert (!(dut.r1_v && dut.r1_t == t) || (rem[t] == 0 && !(m_arvalid && m_arid == t)));
  end
  always_comb if (started) begin
    if (m_arvalid && m_arid < 5'(NID)) i_arl: assert (m_araddr[63:26] == high && m_araddr[25:22] < 4'd9 && active[m_araddr[25:22]] && m_araddr[21] == 0 && m_araddr[5:0] == 0
            && 24'(m_araddr[20:6]) + 24'(m_arlen) + 24'd1 <= ring_size && 7'(m_araddr[11:6]) + 7'(m_arlen[5:0]) + 7'd1 <= 7'd64 && m_arlen < 8'd64);
    i_arid: assert (NID + 8 >= 32 || 32'(m_arid) < NID + 8 || !m_arvalid);
    if (dut.r1_v) i_r1: assert (dut.r1_poll == (dut.r1_t >= 5'(NID)) && 32'(dut.r1_t) < NID + 8);
  end
  for (genvar i = NID + 8; i < 32; i++) begin : unused
    always_comb if (started) i_unused: assert (rem[i] == 0);
  end

  // ================================================================ places: checked, not yet given back
  // the steps of the module
  wire takes = dut.k_v && dut.k_en, k_now = !stale(K);
  wire as_line = takes && k_now && dut.midway, as_head = takes && k_now && !dut.midway && !dut.k_header_bad;
  wire flush = takes && !as_line && !as_head && dut.k_last;
  wire pop = (!dut.d_v || (dut.d_reads && dut.d_rest == 1)) && dut.cw != dut.cr;
  logic [BB:0] pc [0:16];
  logic [15:0][BB:0] cst;                              // first place of every entry of `cf`
  wire [4:0] cn = dut.cw - dut.cr;
  assign pc[16] = ak - (BB+1)'(dut.k_v) - dut.pend;      // start of what is not yet in `cf`
  always_ff @(posedge clk) if ((dut.verify && (dut.v_good || dut.v_last)) || flush) cst[dut.cw[3:0]] <= pc[16];
  for (genvar i = 0; i < 16; i++) begin : pl
    wire [3:0] a = dut.cr[3:0] + 4'(i);
    assign pc[i] = 5'(i) < cn ? cst[a] : pc[16];
    always_comb if (started && 5'(i) < cn) begin
      i_cf1: assert (dut.cf[a][BB:0] != 0 && cst[a] + dut.cf[a][BB:0] == pc[i+1]);
      i_cf2: assert ((BB+1)'(ak - pc[i+1]) < (BB+1)'(ak - pc[i]) && (BB+1)'(ak - pc[i]) <= (BB+1)'(ak - pc[0]) && (BB+1)'(ak - pc[16]) <= (BB+1)'(ak - pc[i]));
    end
  end
  wire [BB:0] d_left = dut.d_v ? dut.d_rest : '0;
  wire [BB:0] keep = ak - dut.r;
  always_comb if (started && p_on) begin
    i_cn: assert (cn <= 5'd15 && (!dut.verify || cn <= 5'd14));
    i_pmax: assert (dut.pend <= (BB+1)'(1 << BB));
    i_tail: assert ((BB+1)'(ak - pc[16]) == dut.pend + (BB+1)'(dut.k_v) && (BB+1)'(ak - pc[16]) <= (BB+1)'(ak - pc[0]) && (BB+1)'(ak - pc[0]) <= keep);
    i_pc0: assert (dut.r + d_left == pc[0]);
    i_keep: assert (keep <= dut.w - dut.r);
    if (dut.d_v) i_d: assert (dut.d_rest != 0);
  end

  // ================================================================ two lines followed from the bus to the machine: 0 as a header, 1 as a line of its message
  // They are picked when their address is asked for: any read, any beat, at any time.
  typedef enum logic [3:0] {NONE, Q, KK, PP, C, DD, XX, OO, DONE} loc_t;
  loc_t st [0:1]; logic [4:0] ti [0:1]; logic [6:0] tb [0:1]; logic [BB:0] ta [0:1]; logic [23:0] tpos [0:1]; logic [3:0] tp [0:1]; logic [511:0] td [0:1];
  logic terr [0:1]; logic good [0:1]; logic [3:0] tc [0:1];
  logic h0, l1; logic [7:0] li;                // 0 is the header of a message; 1 is the line `li` of that message
  logic [BB:0] xa, oa;                         // place of the line in `x_q`, in `o_d`
  logic [1:0][6:0] sel; assign sel = {{1'b0, sel1}, {1'b0, sel0}};
  wire [1:0] pick = {pick1, pick0};
  logic [6:0] b2, b3;
  function automatic logic [31:0] crc_line(input logic [511:0] d); crc_line = dut.crc_join(dut.crc_pieces(d)); endfunction
  function automatic logic hdr_ok(input logic [511:0] d, input logic [23:0] pos, input logic [3:0] p);
    hdr_ok = d[15:0] == 16'h5846 && d[31:16] == session && d[55:32] == pos && d[63:56] == (p == 4'd8 ? 8'd255 : {4'd0, p}) && d[143:136] <= 8'd16; endfunction
  function automatic logic [73:0] summary(input logic [511:0] d, input logic [23:0] pos, input logic [3:0] p, input logic e);
    summary = {d[135:128], hdr_ok(d, pos, p), e, d[191:160], crc_line(d)}; endfunction
  always_ff @(posedge clk) begin
    if (dut.moves) xa <= dut.r;
    if (dut.moves && dut.x_v && !dut.x_header) oa <= xa;
    if (rst || !on) begin h0 <= 1'b0; l1 <= 1'b0; end
    else begin
      if (st[0] == KK && as_head) h0 <= 1'b1;
      if (st[1] == KK && as_line && h0 && st[0] == PP) begin l1 <= 1'b1; li <= m_seen; end
      if (dut.verify && !dut.v_good) begin if (st[0] == PP) h0 <= 1'b0; if (st[1] == PP) l1 <= 1'b0; end
    end
  end
  // the line of which r2 and r3 hold the pieces of the CRC: the CRC is compared here, once, and not for every line followed
  wire [BB:0] r1p = base[dut.r1_t] + (BB+1)'(dut.r1_i);
  wire [73:0] r3s = {dut.r3_n, dut.r3_ok, dut.r3_err, dut.r3_c, dut.r3_b}; logic r3vd; logic [73:0] r3sd;
  logic [511:0] r2d, r3d, r3dd; always_ff @(posedge clk) begin r2d <= dut.r1_d; r3d <= r2d; r3dd <= r3d; r3sd <= r3s; r3vd <= dut.r3_v && !rst; end
  function automatic logic same_sum(input logic [73:0] s, input logic [511:0] d); same_sum = s[73:66] == d[135:128] && s[63:32] == d[191:160] && s[31:0] == crc_line(d); endfunction
  always_comb if (started) begin
    if (dut.line_v && p_on) i_r1p: assert (dut.w - r1p != 0 && dut.w - r1p <= occ && dut.r1_a == r1p[BB-1:0]);      // the place being written is among those not checked yet
    if (dut.r2_v) i_r2d: assert (dut.r2_p == dut.crc_pieces(r2d) && dut.r2_c == r2d[191:160] && dut.r2_n == r2d[135:128]);
    if (dut.r3_v) i_r3d: assert (same_sum(r3s, r3d));
    if (r3vd) i_r4: assert (same_sum(r3sd, r3dd));
  end
  for (genvar t = 0; t < 2; t++) begin : tr
    always_ff @(posedge clk) begin
      if (rst) begin st[t] <= NONE; good[t] <= 1'b0; end
      else if (!on) begin if (st[t] != NONE) st[t] <= DONE; end      // turned off: what is inside is lost
      else case (st[t])
        NONE: if (dut.line_goes && pick[t] && sel[t] < dut.c_len) begin
            st[t] <= Q; ti[t] <= dut.id; tb[t] <= sel[t]; ta[t] <= dut.w + (BB+1)'(sel[t]); tpos[t] <= dut.c_pos + 24'(sel[t]); tp[t] <= dut.c_p; end
        Q: begin
            if (m_rvalid && m_rid == ti[t] && got[ti[t]] == tb[t]) begin td[t] <= m_rdata; terr[t] <= m_rresp != 0; end
            if (dut.q_c && ak == ta[t]) st[t] <= KK;
          end
        KK: if (takes) begin st[t] <= flush ? C : PP; tc[t] <= dut.cw[3:0]; good[t] <= 1'b0; end
        PP: if (dut.verify ? dut.v_good || dut.v_last : flush) begin st[t] <= C; tc[t] <= dut.cw[3:0]; good[t] <= dut.verify && dut.v_good; end
        C: if (pop && dut.cr[3:0] == tc[t]) st[t] <= good[t] ? DD : DONE;
        DD: if (dut.d_reads && dut.r == ta[t]) st[t] <= XX;
        XX: if (dut.moves) st[t] <= dut.x_header ? DONE : OO;
        OO: if (o_ready) st[t] <= DONE;
        default: ;
      endcase
    end
    (* keep *) wire [4:0] case_ti = ti[t];             // some proofs go case by case over it
    wire [6:0] arr = dut.t_arrived[ti[t]], don = dut.t_done[ti[t]];
    wire in4 = dut.r4_v && dut.r4_t == ti[t];
    wire [BB:0] tbk = dut.w - base[ti[t]];
    wire [73:0] su = summary(td[t], tpos[t], tp[t], terr[t]);
    // copies of what goes into `summary_m` for this line, and of the line it was made from
    logic [73:0] sg; logic [511:0] gd; logic sgv;       // sgv: the copies have been taken at least once
    (* keep *) wire tk = st[t] == Q && dut.r3_v && dut.r3_t == ti[t] && b3 == tb[t];
    always_ff @(posedge clk) begin
      if (rst) sgv <= 1'b0; else if (tk) sgv <= 1'b1;
      if (tk) begin sg <= r3s; gd <= r3d; end
    end
    logic tkd, sgvd; logic [511:0] gdd; logic [73:0] sgd;
    always_ff @(posedge clk) begin tkd <= tk && !rst; sgvd <= sgv && !rst; gdd <= gd; sgd <= sg; end
    wire sc_ok = same_sum(sg, gd);
    wire own = st[t] >= KK && st[t] <= OO;         // checked or being checked: the copies stay as they are
    wire [BB-1:0] pl_ = ta[t][BB-1:0];
    wire [3:0] ic = tc[t] - dut.cr[3:0];
    wire alive = st[t] != NONE && st[t] != DONE;
    always_comb if (started) begin
      i_st: assert (st[t] <= DONE && (!alive || p_on));
      if (st[t] == Q) begin
        i_q1: assert (ti[t] < 5'(NID) && dut.busy[ti[t]] && where[ti[t]] != 6'd33 && base[ti[t]] + (BB+1)'(tb[t]) == ta[t] && tb[t] < len[ti[t]] && dut.t_pos[ti[t]] + 24'(tb[t]) == tpos[t] && dut.t_p[ti[t]] == tp[t]);
        i_q2: assert (dut.w - ta[t] != 0 && dut.w - ta[t] <= occ);
        if (dut.r1_v && !dut.r1_poll && dut.r1_t == ti[t] && arr == tb[t]) i_q3: assert (dut.r1_d == td[t] && dut.r1_err == terr[t]);
        if (arr > tb[t]) i_q4: assert (dut.buf_m[pl_] == td[t]);
        if (dut.r2_v && dut.r2_t == ti[t] && b2 == tb[t]) i_q5: assert (r2d == td[t] && dut.r2_err == terr[t] && dut.r2_ok == hdr_ok(td[t], tpos[t], tp[t]));
        if (dut.r3_v && dut.r3_t == ti[t] && b3 == tb[t]) i_q6: assert (r3d == td[t] && dut.r3_err == terr[t] && dut.r3_ok == hdr_ok(td[t], tpos[t], tp[t]));
        if (8'(don) + 8'(in4) > 8'(tb[t])) i_q7: assert (dut.summary_m[pl_] == sg);
        if (dut.r3_v && !(dut.r3_t == ti[t] && b3 == tb[t])) i_ap3: assert (dut.r3_a != pl_);        // what is written now goes somewhere else (same for i_ap1)
      end
      if ((st[t] == Q && 8'(don) + 8'(in4) > 8'(tb[t])) || own) i_sg: assert (sgv && gd == td[t] && sg[65] == hdr_ok(td[t], tpos[t], tp[t]) && sg[64] == terr[t]);
      if (sgv && tkd) i_sc1: assert (sc_ok);        // just taken
      if (sgv && !tkd) i_sc0: assert (sc_ok);       // taken before
      if (sgv) i_sc: assert (sc_ok);
      if (own) i_sd: assert (sg[31:0] == crc_line(td[t]) && sg[63:32] == td[t][191:160]);
      // the same facts one cycle later, on plain copies: so the CRC goes from one place to the other without a choice in the middle
      if (sgvd) i_g4: assert (same_sum(sgd, gdd));
      i_gt: assert (!tkd || (r3vd && gd == r3dd && sg == r3sd));
      i_gk: assert (tkd || (sgv == sgvd && (!sgv || (gd == gdd && sg == sgd))));
      if (st[t] == Q && dut.line_v && !(dut.r1_t == ti[t] && arr == tb[t])) i_ap1: assert (dut.r1_a != pl_);
      if (alive && st[t] != Q && st[t] != XX && st[t] != OO && dut.line_v) i_ap2: assert (dut.r1_a != pl_);
      if (alive && st[t] != Q && st[t] != XX && st[t] != OO) begin i_buf: assert (dut.buf_m[pl_] == td[t]); i_pos: assert (ta[t] - dut.r < ak - dut.r); end
      // the line which leaves the queue now is this one only if it is the turn of its read, at its beat; and then its summary is already in its place
      if (st[t] == Q && dut.q_v && ak == ta[t]) i_fr: assert (dut.q_t == ti[t] && dut.q_i == tb[t]);
      if (st[t] == Q && don > tb[t]) i_nk: assert (!tk);
      if (st[t] == KK) begin i_k1: assert (dut.k_v && ak == ta[t] + 1'b1 && k_pos == tpos[t] && dut.k_p == tp[t]); i_k2: assert (dut.k_q == sg); end
      if (st[t] == PP) i_p1: assert ((BB+1)'(ak - (BB+1)'(dut.k_v) - 1'b1 - ta[t]) < dut.pend && !good[t]);
      if (st[t] == C) i_c1: assert (5'(ic) < cn && dut.cf[tc[t]][BB+1] == !good[t] && (BB+1)'(ta[t] - pc[ic]) < dut.cf[tc[t]][BB:0]);
      if (st[t] == DD) i_d1: assert (dut.d_v && (BB+1)'(ta[t] - dut.r) < dut.d_rest && good[t]);
      if (st[t] == XX) i_x1: assert (dut.x_v && xa == ta[t] && dut.x_q == td[t] && good[t]);
      if (st[t] == OO) i_o1: assert (o_v && oa == ta[t] && o_d == td[t] && good[t]);
      // a line which has not been found good is never read from the buffer towards the machine
      if (dut.d_reads && dut.r == ta[t] && alive && st[t] != XX && st[t] != OO) a_only_good: assert (st[t] == DD && good[t]);
    end
    for (genvar i = 0; i < NID; i++) begin : far
      wire [BB:0] bk = dut.w - base[i];
      always_comb if (started && st[t] == Q && 5'(i) != ti[t] && dut.busy[i]) i_far: assert (bk - (BB+1)'(len[i]) >= tbk && bk >= (BB+1)'(len[i]) || tbk - (BB+1)'(len[ti[t]]) >= bk && tbk >= (BB+1)'(len[ti[t]]));
    end
  end
  // which beat is in the stages of the summary
  always_ff @(posedge clk) begin b2 <= dut.r1_i; b3 <= b2; end
  always_comb if (started) begin
    if (dut.r2_v) i_b2: assert (dut.r2_t < 5'(NID) && dut.busy[dut.r2_t] && b2 < len[dut.r2_t] && dut.r2_a == base[dut.r2_t][BB-1:0] + BB'(b2) && b2 + 7'd1 == dut.t_arrived[dut.r2_t]);
    if (dut.r3_v) i_b3: assert (dut.r3_t < 5'(NID) && dut.busy[dut.r3_t] && b3 < len[dut.r3_t] && dut.r3_a == base[dut.r3_t][BB-1:0] + BB'(b3) && b3 == dut.t_done[dut.r3_t] + 7'(dut.r4_v && dut.r4_t == dut.r3_t));
  end

  logic c_act; logic [4:0] c_out;              // the credits of that header are in `cr_l`; how many have come out
  // ---------------------------------------------------------------- the message
  logic [23:0] m_pos; always_ff @(posedge clk) if (as_head) m_pos <= k_pos;
  wire [7:0] n0 = td[0][135:128];
  wire same_h = dut.h_lot == td[0][79:64] && dut.h_run == td[0][95:80] && dut.h_k == td[0][127:96] && dut.h_n == n0;
  wire [BB:0] i_x = xa - ta[0] - 1'b1, i_r = dut.r - ta[0] - 1'b1;
  always_comb if (started) begin
    if (dut.verify) i_vr: assert (dut.m_rest == 0);
    if (dut.verify && dut.v_p == wp) i_vp: assert ((kh ? k_pos : pn[0]) == m_pos + 24'(dut.pend));      // the next line of p is the one after the message
    if (dut.midway) i_mpos: assert (NK.pos == m_pos + 24'(dut.pend));
    if (!p_on) i_off: assert (!h0 && !l1 && !c_act);
    i_h0: assert ((!h0 || st[0] == PP || (good[0] && st[0] >= C)) && (!l1 || st[1] == PP || (good[1] && st[1] >= C)) && (!l1 || h0));
    if (h0 && st[0] == PP) begin
      i_hp1: assert ((dut.midway || dut.verify) && ta[0] == ak - (BB+1)'(dut.k_v) - dut.pend);
      i_hp2: assert (dut.v_p == tp[0] && dut.m_n == n0 && m_pos == tpos[0]);
      i_hp3: assert (!terr[0] && hdr_ok(td[0], tpos[0], tp[0]));
      i_hp4: assert (dut.m_u == (tr[0].sg[31:0] ^ dut.crc_field(tr[0].sg[63:32]) ^ ~tr[0].sg[63:32]));      // sg, gd: the copies for the header (i_sg, i_sc)
    end
    if (h0 && st[0] >= C) i_hc: assert (!terr[0] && hdr_ok(td[0], tpos[0], tp[0]));
    if (h0 && st[0] == C) i_hc2: assert (pc[4'(tc[0] - dut.cr[3:0])] == ta[0] && dut.cf[tc[0]][BB:0] == (BB+1)'(n0) + 1'b1);
    if (h0 && st[0] == DD) begin i_hd1: assert (dut.d_header); i_hd2: assert (dut.r == ta[0]); i_hd3: assert (dut.d_rest == (BB+1)'(n0) + 1'b1); end
    if (h0 && st[0] == XX) i_hx: assert (dut.x_header);
    if (l1) begin
      i_l: assert ((st[0] == PP) == (st[1] == PP) && (st[0] != C || st[1] == C) && li < n0 && ta[1] == ta[0] + (BB+1)'(li) + 1'b1 && tp[1] == tp[0] && tpos[1] == tpos[0] + 24'(li) + 24'd1);
      if (st[1] == PP) i_lp: assert (st[0] == PP && li < m_seen && (!terr[1] || dut.spoiled));
      else i_le: assert (!terr[1]);
      if (st[1] == C) i_lc: assert (st[0] == C && tc[0] == tc[1]);
      if (st[1] == DD) begin
        i_ld: assert (st[0] == DD || (!dut.d_header && dut.r + dut.d_rest == ta[0] + (BB+1)'(n0) + 1'b1 && (BB+1)'(dut.r - ta[0]) <= (BB+1)'(n0) + 1'b1 && dut.r != ta[0]));
        if (st[0] == XX) i_ld1: assert (dut.r == ta[0] + 1'b1);
        if (st[0] == DONE) i_ld2: assert (same_h && (dut.x_v ? !dut.x_header && xa == dut.r - 1'b1 && xa != ta[0] && dut.h_line == i_x[7:0] : dut.h_line == i_r[7:0]));
        i_ld0: assert (st[0] == DD || st[0] == XX || st[0] == DONE);
      end
      if (st[1] == XX) i_lx: assert (same_h && dut.h_line == li && !dut.x_header && st[0] == DONE);
      if (st[1] == OO) i_lo: assert (st[0] == DONE && {o_lot, o_run, o_k} == {td[0][79:64], td[0][95:80], td[0][127:96]} && o_line == li && o_last == (li + 8'd1 == n0));
    end
    // ---- what the outside sees: a line which comes out is a line of a message whose header passed every check, in its place, with no error on the bus
    if (o_v && st[1] == OO && l1) begin
      a_o_data: assert (o_d == td[1]);
      a_o_head: assert ({o_k, o_run, o_lot} == td[0][127:64] && o_line == li && o_last == (li + 8'd1 == n0));
      a_o_place: assert (tp[1] == tp[0] && tpos[1] == tpos[0] + 24'd1 + 24'(li));
      a_o_checked: assert (hdr_ok(td[0], tpos[0], tp[0]) && !terr[0] && !terr[1]);
    end
    // a message is good only if the CRC says so; the register of the CRC starts from all ones and takes the lines one by one (a_crc_step)
    if (dut.verify && dut.v_good && h0 && st[0] == PP) begin
      a_crc: assert (~(crc_line(td[0]) ^ dut.crc_field(td[0][191:160]) ^ dut.crc_advance(dut.m_s)) == td[0][191:160]);
      if (tp[0] == wp) a_head_msg: assert (tpos[0] == head_from[wp] && dut.pend == (BB+1)'(n0) + 1'b1);
    end
  end
  logic [31:0] p_ms; logic p_line, p_head, p_mine, p_o, p_ol; logic [608:0] p_od; logic p_c; logic [15:0] p_cl;
  always_ff @(posedge clk) begin p_c <= cred_v && !cred_pronto && on; p_cl <= cred_lotto; end
  wire [608:0] o_all = {o_lot, o_run, o_k, o_line, o_last, o_d, 24'd0};
  always_ff @(posedge clk) begin p_ms <= dut.m_s; p_line <= as_line && on; p_head <= as_head && on; p_mine <= st[1] == KK; p_o <= o_v && !o_ready && on; p_od <= o_all; end
  always_comb if (started && p_on) begin
    if (p_line && p_mine) i_ms: assert ((st[1] == PP || st[1] == C) && dut.m_s == (dut.crc_advance(p_ms) ^ tr[1].sg[31:0]));
    if (p_line && p_mine) a_crc_step: assert (dut.m_s == (dut.crc_advance(p_ms) ^ crc_line(td[1])));
    if (p_head) a_crc_start: assert (dut.m_s == 32'hFFFF_FFFF);
    if (!p_line && !p_head && (dut.midway || dut.verify)) a_crc_hold: assert (dut.m_s == p_ms);
    if (p_o) a_o_stable: assert (o_v && o_all == p_od);
    if (p_c) a_cred_stable: assert (cred_v && cred_lotto == p_cl);
  end
  always_comb if (started && !p_on) a_cleared: assert (!o_v && !cred_v);

  // ---------------------------------------------------------------- the credits of that header
  wire [4:0] nc = td[0][140:136];
  wire c_in = st[0] == XX && h0 && dut.moves && dut.x_header && on;
  always_ff @(posedge clk)
    if (rst || !on) begin c_act <= 1'b0; c_out <= '0; end
    else if (c_in && nc != 0) begin c_act <= 1'b1; c_out <= '0; end
    else if (cred_v && cred_pronto && c_act) begin c_out <= c_out + 5'd1; if (dut.cr_n == 5'd1) c_act <= 1'b0; end
  wire [4:0] c_at = 5'(ci) - c_out;
  always_comb if (started && p_on) begin
    if (c_act) i_c: assert (h0 && st[0] == DONE && dut.cr_n != 0 && 6'(dut.cr_n) + 6'(c_out) == 6'(nc) && nc <= 5'd16 && (5'(ci) < c_out || 5'(ci) >= nc || dut.cr_l[c_at[3:0]] == td[0][256 + 16*ci +: 16]));
    if (dut.moves && dut.x_v && dut.x_header && dut.x_q[140:136] != 0) a_cred_over: assert (dut.cr_n == 0);        // never over credits not given yet
    if (c_act && cred_v && c_out == 5'(ci)) a_cred: assert (cred_lotto == td[0][256 + 16*ci +: 16]);
    if (c_act && cred_v && cred_pronto && dut.cr_n == 5'd1) a_cred_all: assert (c_out + 5'd1 == nc);
  end
`ifdef COVER
  // the proof is not empty: from the reset, with every assumption in force, these things do happen
`ifdef EASY
  // the same, with a simple case chosen for the solver (more assumptions, never fewer): two participants, everybody ready, lines with few bits
  always_comb begin
    assume (me == 0 && ring_a == 4'd9 && active == 9'h002 && wp == 4'd1 && session == 16'd1 && high == 0 && cadence == 16'd4 && m_arready && o_ready && cred_pronto && tail_to == '0);
    if (m_rvalid) assume (m_rresp == 0 && m_rdata[511:288] == 0 && m_rdata[255:192] == 0 && m_rdata[159:144] == 0);
  end
`endif
  logic had; always_ff @(posedge clk) had <= !rst && (had || n_message);
  always_comb if (started) begin
    c_line: cover (o_v && st[1] == OO && l1 && li == 8'd1);                      // the line followed comes out, second of its message
    c_cred: cover (c_act && cred_v && c_out == 5'(ci) && ci == 4'd1);            // the credit followed comes out, second of its header
    c_reread: cover (n_reread);                                                  // a message is not good and is read again
    c_again: cover (had && dut.ep_now != 0 && o_v);                              // something good comes out after a message read again
    c_two: cover (m_arvalid && n_open == 6'd3);                                  // four reads in flight
    c_head: cover (head_to[wp] != 0);
    c_quiet: cover (quiet && had && p_on);
    c_late: cover (!on && !p_on && m_rvalid && had);                             // answers which come after the turn-off
    c_ebell: cover (e_bell);
  end
`ifdef EASY
  // the same things as "it has never happened": the job wants this to be FALSE, that is a run where it happens (one question at one depth, much quicker)
  logic [4:0] v_got;
  always_ff @(posedge clk) v_got <= rst ? '0 : v_got | {!on && !p_on && m_rvalid && had, quiet && had && p_on, had && dut.ep_now != 0 && o_v, c_act && cred_v && c_out == 5'(ci) && ci == 4'd1, o_v && st[1] == OO && l1 && li == 8'd1};
  always_comb if (started) begin v_line: assert (!v_got[0]); v_cred: assert (!v_got[1]); v_again: assert (!v_got[2]); v_quiet: assert (!v_got[3]); v_late: assert (!v_got[4]); end
`endif
`endif
`ifdef MORE
  // Job recv-more: what does not need new facts inside, with the same i_* properties, proved by the job without this part.
  // ---- nothing comes out twice: the port has a new line only if one line left `x_q`; that one came from one read of the buffer; every read is of a new place
  logic q_on, q_o, q_x, q_wait, q_reads, q_moves; logic [BB:0] q_r, q_ak;
  always_ff @(posedge clk) begin
    q_on <= on && !rst; q_o <= dut.moves && dut.x_v && !dut.x_header; q_wait <= o_v && !o_ready;
    q_reads <= dut.d_reads; q_moves <= dut.moves; q_x <= dut.x_v; q_r <= dut.r; q_ak <= ak;
  end
  always_comb if (started && q_on) begin
    a_o_once: assert (!(q_o && q_wait) && o_v == (q_o || q_wait));
    a_x_once: assert (dut.x_v == (q_moves ? q_reads : q_x));
    a_r_on: assert (dut.r - q_r <= q_ak - q_r && (!q_reads || dut.r != q_r));
  end
  // ---- credits: as many as the header says, then no more until the next header
  logic [4:0] q_n, q_nc; logic q_took, q_head;
  always_ff @(posedge clk) begin q_n <= dut.cr_n; q_took <= cred_v && cred_pronto; q_head <= dut.moves && dut.x_v && dut.x_header; q_nc <= dut.x_q[140:136]; end
  always_comb if (started && q_on) a_cred_count: assert (cred_v == (dut.cr_n != 0) && dut.cr_n == (q_head && q_nc != 0 ? q_nc : q_n - 5'(q_took)));
  // ---- errors and events
  logic q_bad; always_ff @(posedge clk) q_bad <= !rst && m_rvalid && m_rresp != 0;
  always_comb if (started) a_e_rresp: assert (e_rresp == q_bad);
  logic bad, q_bell;                           // a bell which says it has written beyond the ring, or read beyond what I wrote
  always_comb begin
    bad = 1'b0;
    for (int i = 0; i < 8; i++)
      if (dut.g_val[i] && ((dut.g_dc[i] != 0 && dut.g_dc[i] < 24'h800000 && dut.g_oc[i] > ring_size) || (dut.g_dl[i] != 0 && dut.g_dl[i] < 24'h800000 && dut.g_dl[i] > dut.g_ol[i]))) bad = 1'b1;
  end
  always_ff @(posedge clk) q_bell <= on && !rst && dut.gs == 2'd2 && bad;
  always_comb if (started) a_e_bell: assert (e_bell == q_bell);
  logic [8:0] q_ep; logic [8:0][23:0] q_hf; always_ff @(posedge clk) begin q_ep <= dut.ep_now; q_hf <= head_from; end
  always_comb if (started) begin
    a_n_line: assert (n_line == (q_on && q_o));
    if (q_on) a_n_reread: assert (n_reread == (dut.ep_now != q_ep));
    if (q_on) a_n_message: assert (n_message || head_from == q_hf);
  end
  // ---- error 6: wp has been reading again for a time between 2 and 3 turns of the timer without moving on
  localparam int BS = 18;                    // as in the module
  logic [BS+1:0] c; logic hit, q_hit;          // c: cycles since then, stops at the top; hit: already said
  wire hits = dut.timer == '1 && dut.rereading[wp] && dut.how_long[wp] == 2'd2 && !dut.moves_on[wp] && !dut.clear;
  always_ff @(posedge clk) begin
    c <= !dut.rereading[wp] || dut.moves_on[wp] || dut.clear ? '0 : c == '1 ? c : c + 1'b1;
    hit <= dut.rereading[wp] && !dut.moves_on[wp] && !dut.clear && (hit || hits); q_hit <= hits;
  end
  logic any, q_any;
  always_comb begin any = 1'b0; for (int p = 0; p < 9; p++) if (dut.timer == '1 && dut.rereading[p] && dut.how_long[p] == 2'd2 && !dut.moves_on[p] && !dut.clear) any = 1'b1; end
  always_ff @(posedge clk) q_any <= any;
  wire [BS+2:0] t_all = {1'b0, dut.how_long[wp], dut.timer};
  always_comb if (started) begin
    if (!dut.rereading[wp]) i_stk0: assert (dut.how_long[wp] == 0 && c == 0 && !hit);
    if (dut.rereading[wp]) i_stk1: assert (dut.how_long[wp] <= 2'd2 && (BS+3)'(c) + ((BS+3)'(1) << BS) > t_all && (hit || (BS+3)'(c) <= t_all));
    if (hits) a_stuck_not_before: assert (c >= (BS+2)'(2) << BS);
    if (c >= (BS+2)'(3) << BS) a_stuck_not_after: assert (hit);
    if (q_hit) a_e_stuck: assert (e_stuck);
    a_e_stuck_only: assert (!e_stuck || q_any);
  end
`endif
endmodule
