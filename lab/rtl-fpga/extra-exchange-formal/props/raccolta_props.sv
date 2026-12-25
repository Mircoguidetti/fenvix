// fnx4_raccolta, original file with small sizes: values of the XSEND queues -> lines of the lots -> tx port. Properties at the ports, with the tables as the host loaded them.
// Contract: ISA-v4 §5.1, PROGETTO-core-v4 §2.3; the tx port as SCAMBIO.md §5 wants it.
// Environment: tables loaded before the run and well formed (as carica4.py makes them); credit: a lot is started again only when one of its Q places is free, and a place
// is free only after the last line of that copy has gone out; the steps of a period are not more than its cycles; one landed cycle at a time.
// Several runs: a new one can start when the steps of the last one are done (`vuota`), also with its lines still going out; run number and j are free between runs.
// No step at all (n_passi = 0) is allowed. The tables of a lot which no step names can hold anything. The head of a queue is good only from the start of the first step that
// reads it to its pop: before, it can change at every cycle (in the machine the value may not have come yet).
module raccolta_props #(
  parameter int N = 2, parameter int CN = 2, parameter int DT = 1, parameter int NLOT = 2, parameter int NRAC = 4, parameter int NRIGHE = 8
) (
  input logic clk, rst, prep_inizio, atterra, tx_pronto, pick, again, input logic [31:0] j, input logic [15:0] corsa, vcpl,
  input logic [$clog2(NRAC):0] n_passi, input logic [2:0] q_max, input logic [N-1:0][15:0] testa, input logic [$clog2(NLOT)-1:0] wl, input logic wn, wi
);
  localparam int LB = $clog2(NLOT), RB = $clog2(NRAC), HB = $clog2(NRIGHE);
  logic [15:0] x_testa [N]; always_comb for (int n = 0; n < N; n++) x_testa[n] = testa[n];
  logic [N-1:0] x_togli; logic partito_v, vuota, tx_v, tx_ultima; logic [LB-1:0] partito_l; logic [7:0] tx_a, tx_riga; logic [15:0] tx_lotto, tx_corsa; logic [31:0] tx_k; logic [511:0] tx_d;
  logic [15:0] land;
  wire atterra_fine = atterra && land + 16'd1 == vcpl;
  fnx4_raccolta #(.N(N), .CN(CN), .DT(DT), .NLOT(NLOT), .NRAC(NRAC), .NRIGHE(NRIGHE)) dut (.*, .tr_we(1'b0), .tr_wa('0), .tr_wd('0), .dp_we(1'b0), .dp_wa('0), .dp_wd('0));

  // ---------------------------------------------------------------- the run: reset, preparation, then cycles which land
  logic started = 1'b0, run;
  logic [31:0] sk; logic signed [2:0] ahead;          // Vcycle of the steps; landed periods not yet collected (-1: collected before its last cycles)
  logic [RB:0] np_q; logic [2:0] q_q; logic [15:0] v_q, c_q; logic [LB-1:0] wl_q; logic wn_q, wi_q; logic [31:0] j_q;
  always_ff @(posedge clk) begin
    started <= 1'b1; np_q <= n_passi; q_q <= q_max; v_q <= vcpl; c_q <= corsa; wl_q <= wl; wn_q <= wn; wi_q <= wi; j_q <= j;
    if (rst) begin run <= 1'b0; land <= '0; end
    else begin if (prep_inizio) run <= 1'b1; else if (again && vuota && ahead == 0 && land == 0 && !atterra) run <= 1'b0; if (atterra) land <= atterra_fine ? 16'd0 : land + 16'd1; end
  end
  always_comb begin
    assume (rst == !started);
    if (started) assume (n_passi == np_q && q_max == q_q && vcpl == v_q && wl == wl_q && wn == wn_q && wi == wi_q);
    if (started && run) assume (corsa == c_q);
    if (!started || rst || run) assume (!prep_inizio);
    if (!run) assume (!atterra);
    assume (q_max >= 3'd1 && q_max <= 3'd4 && 32'(n_passi) <= NRAC && vcpl != 0 && 16'(n_passi) <= vcpl);
  end

  // ---------------------------------------------------------------- the tables, well formed
  typedef struct packed { logic last; logic [LB-1:0] lot; logic [7:0] row; logic [15:0] when_; logic [CN-1:0][17:0] lane; } step_t;
  step_t T [0:NRAC-1];
  for (genvar s = 0; s < NRAC; s++) begin : tab
    wire [127:0] w = {dut.g_tr[1].tr[s], dut.g_tr[0].tr[s]};
    assign T[s] = '{last: w[32], lot: w[16 +: LB], row: w[29:22], when_: w[15:0], lane: w[33 +: 18*CN]};
  end
  logic [NLOT-1:0][7:0] rows; logic [NLOT-1:0][HB:0] first;
  always_comb for (int l = 0; l < NLOT; l++) begin rows[l] = dut.d_forma[l][23:16]; first[l] = (HB+1)'(dut.d_forma[l][15:0]); end
  logic [NLOT-1:0] named; always_comb for (int l = 0; l < NLOT; l++) begin named[l] = 1'b0; for (int s = 0; s < NRAC; s++) if (s < 32'(n_passi) && T[s].lot == LB'(l)) named[l] = 1'b1; end
  always_comb begin
    for (int l = 0; l < NLOT; l++) if (named[l]) begin
      assume (rows[l] >= 8'd1 && 32'(dut.d_forma[l][15:0]) + 32'(rows[l]) * 32'(q_max) <= NRIGHE);
      for (int m = 0; m < l; m++) if (named[m]) assume (32'(first[l]) + 32'(rows[l]) * 32'(q_max) <= 32'(first[m]) || 32'(first[m]) + 32'(rows[m]) * 32'(q_max) <= 32'(first[l]));
      if (!started) assume (dut.copia[l] == 0 && dut.inizio[l] == HB'(first[l]));                 // written together with d_forma
    end
    for (int s = 0; s < NRAC; s++) if (s < 32'(n_passi)) begin
      assume (T[s].row < rows[T[s].lot] && T[s].when_ < vcpl);
      if (s > 0) assume (T[s].when_ >= T[s-1].when_);
      for (int i = 0; i < CN; i++) if (T[s].lane[i][0]) assume (32'(T[s].lane[i][11:1]) < N);
      for (int i = 0; i < CN; i++) for (int k = 0; k < i; k++) if (T[s].lane[i][0] && T[s].lane[k][0]) assume (T[s].lane[i][11:1] != T[s].lane[k][11:1] && T[s].lane[i][17:13] != T[s].lane[k][17:13]);
      // the last step of a lot is the last one that names it, and every lot named has one
      for (int r = 0; r < NRAC; r++) if (r < 32'(n_passi) && T[r].lot == T[s].lot && r > s) assume (!T[s].last);
      begin
        automatic logic any = 1'b0;
        for (int r = 0; r < NRAC; r++) if (r < 32'(n_passi) && r >= s && T[r].lot == T[s].lot && T[r].last) any = 1'b1;
        assume (any);
      end
      // a word of a lot is written once
      for (int r = 0; r < s; r++) if (T[r].lot == T[s].lot && T[r].row == T[s].row)
        for (int i = 0; i < CN; i++) for (int k = 0; k < CN; k++) if (T[s].lane[i][0] && T[r].lane[k][0]) assume (T[s].lane[i][17:13] != T[r].lane[k][17:13]);
    end
  end

  // ---------------------------------------------------------------- the steps, as the contract reads them
  wire go = dut.parte; wire step_t S = T[dut.ir];
  wire fin = {1'b0, dut.ir} + 1'b1 == n_passi;
  always_ff @(posedge clk)
    if (rst || prep_inizio) begin sk <= j; ahead <= '0; end
    else if (n_passi != 0) begin if (go && fin) sk <= sk + 32'd1; ahead <= ahead + (atterra_fine ? 3'sd1 : 3'sd0) - (go && fin ? 3'sd1 : 3'sd0); end
  // credit: copies of each lot started and not yet gone out for good (last line taken)
  wire txd = tx_v && tx_pronto;
  logic [NLOT-1:0][2:0] out; logic [NLOT-1:0] open_;   // open_: a copy has been started and not finished
  logic [LB-1:0] tx_l; always_ff @(posedge clk) if (dut.m_en) tx_l <= dut.fl_lotto;   // whose line is at the port (the number at the port is the one of the reader)
  always_ff @(posedge clk)
    if (rst) begin out <= '0; open_ <= '0; end
    else for (int l = 0; l < NLOT; l++) begin
      automatic logic st, en; st = go && S.lot == LB'(l) && !open_[l]; en = txd && tx_ultima && tx_l == LB'(l);
      if (go && S.lot == LB'(l)) open_[l] <= !S.last;
      out[l] <= out[l] + 3'(st) - 3'(en);
    end
  always_comb if (go && !open_[S.lot]) assume (out[S.lot] < q_max);
  // progress: [n] the last step of a lot started n cycles ago; complete lots not yet gone out; cycles in a row in which one could have a line at the port and has not
  logic [2*DT+2:1][LB-1:0] h_lot; always_ff @(posedge clk) h_lot <= {h_lot[2*DT+1:1], S.lot};
  logic [2*DT+2:0] h_last; always_comb h_last[0] = go && S.last; always_ff @(posedge clk) h_last[2*DT+2:1] <= rst ? '0 : h_last[2*DT+1:0];
  logic [2*DT+2:1] h_go; always_ff @(posedge clk) h_go <= rst ? '0 : {h_go[2*DT+1:1], go};       // steps started in the last cycles, still on their way
  logic [3:0] ready; logic [1:0] still;
  always_ff @(posedge clk) begin ready <= rst ? 4'd0 : ready + 4'(partito_v) - 4'(txd && tx_ultima); still <= rst || ready == 0 || tx_v ? 2'd0 : still + 2'd1; end

  // ---------------------------------------------------------------- one word followed: lane wi of any step, from core wn
  // pops asked by the steps before it, and pops seen at the port: the value is the one at the head when they are equal
  logic [15:0] ask, seen; logic [15:0] h_q; logic h_pop;
  logic reads; always_comb begin reads = 1'b0; for (int i = 0; i < CN; i++) if (S.lane[i][0] && S.lane[i][11:1] == 11'(wn)) reads = 1'b1; end
  logic rd_v; logic [15:0] rd; wire good = (go && reads) || (rd_v && $signed(rd - seen) >= 0); logic good_q;     // rd: last place of the queue which a step has asked to read
  logic asks; always_comb begin asks = 1'b0; for (int i = 0; i < CN; i++) if (S.lane[i][0] && S.lane[i][11:1] == 11'(wn) && S.lane[i][12]) asks = 1'b1; end
  always_ff @(posedge clk) begin
    if (rst) begin ask <= '0; seen <= '0; end else begin ask <= ask + 16'(go && asks); seen <= seen + 16'(x_togli[wn]); end
    h_q <= testa[wn]; h_pop <= x_togli[wn] || rst; good_q <= good && !rst; if (rst) rd_v <= 1'b0; else if (go && reads) begin rd_v <= 1'b1; rd <= ask; end
  end
  always_comb if (started && good_q && !h_pop) assume (testa[wn] == h_q);
  logic got, know, full; logic [15:0] idx, val, tc_; logic [31:0] tk; logic [7:0] trow; logic [4:0] tpar; logic [LB-1:0] tl; logic [2:0] bef;   // bef: whole copies of tl to come out first
  always_ff @(posedge clk)
    if (rst) begin got <= 1'b0; know <= 1'b0; end
    else begin
      if (!got && go && pick && S.lane[wi][0] && S.lane[wi][11:1] == 11'(wn)) begin
        got <= 1'b1; know <= 1'b0; idx <= ask; tk <= sk; tc_ <= corsa; trow <= S.row; tpar <= S.lane[wi][17:13]; tl <= S.lot;
        bef <= out[S.lot] - 3'(open_[S.lot]) - 3'(txd && tx_ultima && tx_l == S.lot);
      end else if (got && txd && tx_ultima && tx_l == tl) begin bef <= bef - 3'd1; if (bef == 0) got <= 1'b0; end
      if (got && !know && seen == idx) begin know <= 1'b1; val <= testa[wn]; end
    end
  wire mine = tx_v && got && tx_l == tl && bef == 0;
  // ---------------------------------------------------------------- the tx port
  logic w_st; logic [584:0] was; wire [584:0] now = {tx_a, tx_lotto, tx_corsa, tx_k, tx_riga, tx_ultima, tx_d}; logic mid; logic [7:0] next; logic [LB-1:0] cl; logic [31:0] ck; logic [15:0] cc;
  always_ff @(posedge clk) begin
    w_st <= tx_v && !tx_pronto && !rst; was <= now;
    if (rst) begin mid <= 1'b0; next <= '0; end else if (txd) begin mid <= !tx_ultima; next <= tx_ultima ? 8'd0 : tx_riga + 8'd1; cl <= tx_l; ck <= tx_k; cc <= tx_corsa; end
  end
  always_comb if (started) begin
    if (go) begin
      a_when: assert (ahead > 0 || (ahead == 0 && land > S.when_));           // the XSEND of the step has landed
      a_step: assert (run && dut.kw == sk);
    end
    if (n_passi == 0) a_none: assert (vuota && !tx_v && !partito_v && x_togli == 0);
    if (run && !prep_inizio && n_passi != 0 && (ahead > 0 || (ahead == 0 && land > S.when_))) a_go: assert (go);     // it does not wait: a step starts as soon as its XSEND has landed
    a_part: assert (partito_v == h_last[2*DT+2] && (!partito_v || partito_l == h_lot[2*DT+2]));                                                      // and its lot is complete 2 DT + 2 cycles after the last step
    a_out: assert (still <= 2'd1);                                                                    // a complete lot goes out: with the port free, no two cycles without a line
    a_lag: assert (ahead >= -3'sd1 && ahead <= 3'sd1);
    if (w_st) a_stable: assert (tx_v && now == was);
    if (tx_v) begin
      a_row: assert (tx_riga == next && tx_ultima == (tx_riga + 8'd1 == rows[tx_l]));         // rows 0, 1, 2 ... of one lot, no other lot in between
      a_lot: assert (tx_a == dut.d_capo[tx_l][7:0] && tx_lotto == dut.d_capo[tx_l][23:8] && (!mid || (tx_l == cl && tx_k == ck && tx_corsa == cc)));
      a_real: assert (out[tx_l] != 0);                              // only copies which have been filled
    end
    if (mine) a_k: assert (tx_k == tk && tx_corsa == tc_);
    if (mine && tx_riga == trow) a_word: assert (know && tx_d[tpar*16 +: 16] == val);
    a_pops: assert (ask - seen <= 16'd1 + 16'(DT));                                                // never more pops than asked, and soon
    if (vuota) a_empty: assert (open_ == 0 && !partito_v);
    a_vuota: assert (vuota == ((n_passi == 0 || (ahead == 0 && land == 0)) && h_go == 0));          // `vuota` exactly when only whole periods have landed, all their steps have started and none is on its way: fnx4_passo stops on it
`ifdef COVER
    c_word: cover (mine && tx_riga == trow && trow == 8'd1 && idx == 16'd2);
    c_two: cover (tx_v && tx_l == 1 && tx_k == j_q + 32'd1);
    c_wait: cover (out[0] == 3'd2 && w_st && tx_l == 0);
    c_again: cover (mine && tx_corsa != corsa && prep_inizio);
    c_none: cover (n_passi == 0 && land == 16'd1);
    c_junk: cover (tx_v && tx_l == 0 && !named[1] && rows[1] == 8'd0);
    c_lag: cover (ahead == 3'sd1 && go);
`endif
  end
`ifdef IND
  // ---------------------------------------------------------------- what is always true inside the module: with these the rules without the words hold for any number of cycles
  localparam int FB = LB + 2; localparam int NF = 1 << FB;
  wire [FB:0] n_fl = dut.fw - dut.fr; wire [LB+HB+15+32:0] head = dut.fl[dut.fr[FB-1:0]];
  logic [NF-1:0] in_; always_comb for (int i = 0; i < NF; i++) in_[i] = (FB+1)'(FB'(i - 32'(dut.fr[FB-1:0]))) < n_fl;               // places of the queue of the lots which are taken
  logic [NLOT-1:0][4:0] held; logic [NLOT-1:0] begun, over;
  always_comb begin
    for (int l = 0; l < NLOT; l++) begin
      begun[l] = 1'b0; over[l] = 1'b0;
      for (int s = 0; s < NRAC; s++) if (s < 32'(dut.ir) && T[s].lot == LB'(l)) begin begun[l] = 1'b1; if (T[s].last) over[l] = 1'b1; end
      held[l] = 5'(open_[l]) + 5'(tx_v && tx_ultima && tx_l == LB'(l)) + 5'(dut.a_v && dut.a_ultimo && dut.a_lotto == LB'(l)) + 5'(dut.b_v && dut.b_ultimo && dut.b_lotto == LB'(l));
      for (int d = 1; d <= 2*DT; d++) held[l] = held[l] + 5'(dut.passo[d].v && dut.passo[d].ultimo && dut.passo[d].lotto == LB'(l));
      for (int i = 0; i < NF; i++) held[l] = held[l] + 5'(in_[i] && dut.fl[i][LB-1:0] == LB'(l));
    end
  end
  logic [15:0] flying; always_comb begin flying = '0; for (int d = 1; d <= DT; d++) flying = flying + 16'(dut.togli[d][wn]); end
  always_comb if (started) begin
    i_rel: assert ((dut.rel == ahead || n_passi == 0) && dut.ta == land && dut.kw == sk && land < vcpl);
    if (run) begin
      i_step: assert (dut.pw[127:0] == {dut.g_tr[1].tr[dut.ir], dut.g_tr[0].tr[dut.ir]} && (n_passi == 0 ? dut.ir == 0 : 32'(dut.ir) < 32'(n_passi)));
      if (n_passi != 0) begin
        i_early: assert (ahead != -3'sd1 || dut.ir == 0);
        if (ahead == 0 && dut.ir != 0) i_after: assert (land > T[dut.ir - 1'b1].when_);
        if (ahead == 1) i_time: assert (32'(n_passi) - 32'(dut.ir) <= 32'(vcpl) - 32'(land));
      end
      i_open: assert (open_ == (begun & ~over));
    end else i_none: assert (open_ == 0 && ahead == 0 && land == 0);
    for (int l = 0; l < NLOT; l++) assert (5'(out[l]) == held[l] && out[l] <= q_max);
    for (int d = 1; d <= 2*DT; d++) assert (h_go[d] == dut.passo[d].v);
    i_go_ab: assert (h_go[2*DT+1] == dut.a_v && h_go[2*DT+2] == dut.b_v);
    for (int d = 1; d <= 2*DT; d++) assert (h_last[d] == (dut.passo[d].v && dut.passo[d].ultimo) && (!dut.passo[d].v || h_lot[d] == dut.passo[d].lotto));
    i_last: assert (h_last[2*DT+1] == (dut.a_v && dut.a_ultimo) && (!dut.a_v || h_lot[2*DT+1] == dut.a_lotto));
    for (int i = 0; i < NF; i++) if (in_[i]) assert (named[dut.fl[i][LB-1:0]]);
    for (int d = 1; d <= 2*DT; d++) if (dut.passo[d].v) assert (named[dut.passo[d].lotto]);
    if (dut.a_v) i_na: assert (named[dut.a_lotto]);
    if (dut.b_v) i_nb: assert (named[dut.b_lotto]);
    i_fifo: assert (32'(n_fl) <= NF && 5'(ready) == 5'(n_fl) + 5'(tx_v && tx_ultima));
    i_still: assert (still == 0 || tx_v);
    i_mid: assert ((dut.riga == 0 || n_fl != 0) && mid == (next != 0) && (n_fl == 0 || dut.riga < rows[head[LB-1:0]]));
    if (tx_v) begin
      i_tx: assert (named[tx_l] && tx_riga < rows[tx_l] && dut.riga == (tx_ultima ? 8'd0 : tx_riga + 8'd1) && (!mid || (tx_l == cl && tx_k == ck && tx_corsa == cc)));
      if (!tx_ultima) i_same: assert (n_fl != 0 && head[LB-1:0] == tx_l && head[LB+HB +: 32] == tx_k && head[LB+HB+32 +: 16] == tx_corsa);
    end else i_idle: assert (dut.riga == 0 && next == 0);
    for (int d = 1; d <= DT; d++) assert (dut.togli[d] == 0 || dut.passo[d].v);
    i_ask: assert (ask - seen == flying);
  end
  // ---------------------------------------------------------------- the word which is followed: where it is, and that nothing covers it
  localparam int PB = 2*DT + 2;                       // stages: 1 .. 2 DT the steps in flight, then a, then b, which writes the memory
  typedef logic [RB-1:0] st_t;
  logic [PB:1] pv, pu_; logic [PB:1][LB-1:0] pl; logic [PB:1][31:0] pk; st_t [PB:1] si; st_t fi;     // valid, last, lot, Vcycle; which step of the table it is
  logic [4:0] age; logic [2:0] lat; logic [1:0] pc, b_c; logic [HB-1:0] place;                     // cycles since the start of the followed step; copies of tl started after its own; its place
  always_comb begin
    for (int d = 1; d <= 2*DT; d++) begin pv[d] = dut.passo[d].v; pu_[d] = dut.passo[d].v && dut.passo[d].ultimo; pl[d] = dut.passo[d].lotto; pk[d] = dut.passo[d].k; end
    pv[PB-1] = dut.a_v; pu_[PB-1] = dut.a_v && dut.a_ultimo; pl[PB-1] = dut.a_lotto; pk[PB-1] = dut.a_k; pv[PB] = dut.b_v; pu_[PB] = dut.b_v && dut.b_ultimo; pl[PB] = dut.b_lotto; pk[PB] = dut.b_k;
  end
  always_ff @(posedge clk) begin
    si <= {si[PB-1:1], dut.ir}; b_c <= dut.copia[dut.a_lotto];
    if (!got) begin age <= 5'd1; fi <= dut.ir; lat <= 3'd0; end
    else begin
      age <= age + 5'(age != '1); if (go && S.lot == tl && !open_[tl]) lat <= lat + 3'd1;
      if (32'(age) == PB - 1) begin place <= dut.inizio[tl]; pc <= dut.copia[tl]; end
    end
  end
  wire [4:0] lg = 5'(lat) + 5'd1 - 5'(open_[tl]);     // copies of tl whose last step has started, from the followed one on
  logic [PB:0][4:0] ls; always_comb begin ls[0] = '0; for (int d = 1; d <= PB; d++) ls[d] = ls[d-1] + 5'(pu_[d] && pl[d] == tl); end      // last steps of tl in the first d stages
  wire hd = tx_v && tx_ultima && tx_l == tl;
  logic [NF-1:0][4:0] rank_; always_comb for (int i = 0; i < NF; i++) begin                            // whole copies of tl which go out before the one at place i
    rank_[i] = 5'(hd); for (int k = 0; k < NF; k++) if (in_[k] && dut.fl[k][LB-1:0] == tl && FB'(k - 32'(dut.fr[FB-1:0])) < FB'(i - 32'(dut.fr[FB-1:0]))) rank_[i] = rank_[i] + 5'd1;
  end
  logic [15:0] ahead_pop; always_comb begin ahead_pop = '0; for (int d = 1; d <= DT; d++) if (d > 32'(age)) ahead_pop = ahead_pop + 16'(dut.togli[d][wn]); end
  function automatic logic [HB:0] base_(input logic [LB-1:0] l, input logic [1:0] c); base_ = (HB+1)'(32'(first[l]) + 32'(rows[l]) * 32'(c)); endfunction
  logic [31:0][15:0] mem_r; for (genvar i = 0; i < 32; i++) begin : look assign mem_r[i] = dut.g_mem[i].m[HB'(place + HB'(trow))]; end
  wire [15:0] mem_w = mem_r[tpar];
  always_comb if (started) begin
    for (int l = 0; l < NLOT; l++) if (named[l]) assert (3'(dut.copia[l]) < q_max && dut.inizio[l] == HB'(base_(LB'(l), dut.copia[l])));
    for (int d = 1; d <= 2*DT; d++) if (pv[d]) assert (32'(si[d]) < 32'(n_passi) && pl[d] == T[si[d]].lot && pu_[d] == T[si[d]].last && dut.passo[d].riga == T[si[d]].row && dut.passo[d].corsie == T[si[d]].lane);
    if (dut.a_v) begin
      i_a: assert (32'(si[PB-1]) < 32'(n_passi) && pl[PB-1] == T[si[PB-1]].lot && dut.a_ultimo == T[si[PB-1]].last && dut.a_riga == T[si[PB-1]].row);
      for (int i = 0; i < CN; i++) assert (dut.a_cv[i] == T[si[PB-1]].lane[i][0] && dut.a_cp[i] == T[si[PB-1]].lane[i][17:13]);
    end
    if (dut.b_v) begin
      i_b: assert (32'(si[PB]) < 32'(n_passi) && pl[PB] == T[si[PB]].lot && 3'(b_c) < q_max && dut.b_inizio == HB'(base_(pl[PB], b_c)) && dut.b_ind == HB'(base_(pl[PB], b_c)) + HB'(T[si[PB]].row));
      for (int i = 0; i < 32; i++) assert (!dut.b_we[i] || (T[si[PB]].lane[0][0] && 32'(T[si[PB]].lane[0][17:13]) == i) || (T[si[PB]].lane[1][0] && 32'(T[si[PB]].lane[1][17:13]) == i));
    end
    if (got) begin
      i_who: assert (age != 0 && 32'(fi) < 32'(n_passi) && T[fi].lot == tl && T[fi].row == trow && T[fi].lane[wi][0] && T[fi].lane[wi][11:1] == 11'(wn) && T[fi].lane[wi][17:13] == tpar);
      i_acc: assert (5'(out[tl]) == 5'(bef) + 5'd1 + 5'(lat));
      if (32'(age) <= PB) i_at: assert (pv[age] && si[age] == fi && pl[age] == tl && pk[age] == tk);
      if (lg == 0) i_open_: assert (open_[tl] && dut.ir > fi && run && sk == tk);
      if (lg == 0 || ls[PB] >= lg) i_run: assert (run && corsa == tc_);
      if (32'(age) < PB) i_low: assert (ls[age] <= lg && (lg == 0 || ls[age] == lg));
      for (int d = 1; d <= PB; d++) if (d < 32'(age) && pv[d] && pl[d] == tl) begin
        assert (ls[d] <= lg && lg - ls[d] <= 5'(lat));
        if (ls[d] == lg) assert (si[d] > fi && pk[d] == tk);
      end
      // the value: at the head of the queue, then through the registers
      if (32'(age) <= DT) begin
        i_head: assert (idx - seen == ahead_pop && rd_v && rd - idx <= 16'(age) && ask - idx <= 16'(age));
        if (know) i_know: assert (seen == idx && val == h_q && good_q && !h_pop);
      end else i_known: assert (know);
      if (32'(age) > DT && 32'(age) <= 2*DT) i_reg: assert (dut.testa[32'(age) - DT][wn] == val);
      if (32'(age) == PB - 1) i_da: assert (dut.a_cd[wi] == val);
      if (32'(age) == PB) i_db: assert (dut.b_we[tpar] && dut.b_d[tpar*16 +: 16] == val);
      // its place, and the copies written after it
      if (32'(age) >= PB) begin
        i_place: assert (3'(pc) < q_max && place == HB'(base_(tl, pc)) && dut.copia[tl] == 2'((5'(pc) + (lg - ls[PB-1])) % 5'(q_max)) && ls[PB-1] <= lg);
        if (dut.b_v && pl[PB] == tl) i_bc: assert (b_c == 2'((5'(pc) + (lg - ls[PB])) % 5'(q_max)) && ls[PB] <= lg);
      end
      if (32'(age) > PB) i_mem: assert (mem_w == val);
      // the copy in the queue of the lots, and at the port
      for (int i = 0; i < NF; i++) if (in_[i] && dut.fl[i][LB-1:0] == tl && rank_[i] == 5'(bef)) assert (32'(age) > PB && dut.fl[i][LB+HB +: 32] == tk && dut.fl[i][LB+HB+32 +: 16] == tc_ && dut.fl[i][LB +: HB] == place);
      if (mine) i_mine: assert (32'(age) > PB && tx_k == tk && tx_corsa == tc_ && (tx_riga != trow || tx_d[tpar*16 +: 16] == val));
    end
  end
`endif
endmodule
