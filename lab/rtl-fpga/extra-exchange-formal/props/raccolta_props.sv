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
    assume (q_max >= 3'd1 && q_max <= 3'd4 && 32'(n_passi) <= NRAC && 16'(n_passi) <= vcpl);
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
  wire part_l = partito_v && partito_l == tl;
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
    a_lag: assert (ahead >= -3'sd1 && ahead <= 3'sd1);
    if (w_st) a_stable: assert (tx_v && now == was);
    if (tx_v) begin
      a_row: assert (tx_riga == next && tx_ultima == (tx_riga + 8'd1 == rows[tx_l]));         // rows 0, 1, 2 ... of one lot, no other lot in between
      a_lot: assert (tx_a == dut.d_capo[tx_l][7:0] && tx_lotto == dut.d_capo[tx_l][23:8] && (!mid || (tx_l == cl && tx_k == ck && tx_corsa == cc)));
      a_real: assert (out[tx_l] != 0);                              // only copies which have been filled
    end
    if (mine) a_k: assert (tx_k == tk && tx_corsa == tc_);
    if (mine && tx_riga == trow) a_word: assert (know && tx_d[tpar*16 +: 16] == val);
    a_pops: assert (seen <= ask && ask - seen <= 16'd1 + 16'(DT));
    if (vuota && run && ahead == 0 && land == 0) a_empty: assert (open_ == 0 && !partito_v);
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
endmodule
