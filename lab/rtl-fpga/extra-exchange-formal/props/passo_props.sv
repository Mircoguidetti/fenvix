// fnx4_passo, original file with small sizes: when the cores may emit. Contract: ISA-v4 §2.6, §5.2-5.4, PROGETTO-core-v4 §2.2. The rules are read at the cycle of the decision
// (`via` inside the module); the ports av_d, fine_d, atterra, atterra_fine and j_ap_su are proved to be that decision, later by the right number of cycles.
// Environment: agenda in order of cycle, one entry per lot; lots enter the cassettes in order and only when §5.2 opens them; a lot leaves only after its first cycle has been emitted and
// its credit comes back only after it has left; the stop words come in order, that of Vcycle k from period k - 1 on, also before this FPGA emits anything (the word comes from another FPGA; ISA-v4 5.2); the start comes only when the engine is still. All the FPGAs of a
// run stop after the same Vcycle (ISA-v4 2.6), so no state lot of a Vcycle after the last one exists. `racc_vuota` says no when a lot whose cycles have landed has not left (proved for
// fnx4_raccolta: a_empty, a_part).
module passo_props #(
  parameter int L = 3, parameter int DP = 1, parameter int HMAX = 2, parameter int NLOT = 2, parameter int NAG = 4
) (
  input logic clk, rst, avvio, fermi, ha_fermata, j_we, pronto_v, partito_v, cred_v, ferm_v, racc_vuota, cons_ferma,
  input logic [15:0] vcpl, maschera, ferm_w, input logic [31:0] n_vcycle, j_wd, input logic [2:0] q_max, input logic [$clog2(NAG):0] n_agenda,
  input logic [$clog2(NLOT)-1:0] pronto_l, partito_l, cred_l, wl, input logic [$clog2(NAG)-1:0] we
);
  localparam int LB = $clog2(NLOT), AB = $clog2(NAG);
  localparam logic [1:0] FERMO = 0, PREP = 1, CORSA = 2, SCOLO = 3;
  // two kinds of arrival, one per lot: lot l arrives if `arr[l]`, it is a state lot if `sta[l]`; a lot which leaves has a credit entry
  logic [NLOT-1:0] arr, sta, lea; logic [LB:0] n_stato;
  logic [1:0] stato; logic attivo, prep_inizio, attivo_d, prep_inizio_d, prep_fine_d, av_d, fine_d, atterra, atterra_fine, j_ap_su, ferm_k0; logic [31:0] j, j_ap, fatti; logic [15:0] t, parola; logic [2:0] v_n;
  wire pronto_stato = sta[pronto_l];
  fnx4_passo #(.L(L), .DP(DP), .HMAX(HMAX), .NLOT(NLOT), .NAG(NAG)) dut (.*, .ag_we(1'b0), .ag_wa('0), .ag_wd('0), .v_l(wl));

  logic started = 1'b0; logic [15:0] v_q, m_q; logic [31:0] n_q; logic [2:0] q_q; logic [AB:0] a_q; logic [LB-1:0] wl_q; logic [AB-1:0] we_q; logic fe_q, ha_q;
  always_ff @(posedge clk) begin started <= 1'b1; v_q <= vcpl; m_q <= maschera; n_q <= n_vcycle; q_q <= q_max; a_q <= n_agenda; wl_q <= wl; we_q <= we; fe_q <= fermi; ha_q <= ha_fermata; end
  logic [1:0] stato_q; always_ff @(posedge clk) stato_q <= rst ? FERMO : stato;
  always_comb begin
    assume (rst == !started);
    if (started) assume (vcpl == v_q && q_max == q_q && n_agenda == a_q && wl == wl_q && we == we_q);
    if (started && !(stato == FERMO && stato_q == FERMO)) assume (maschera == m_q && n_vcycle == n_q && fermi == fe_q && ha_fermata == ha_q);     // chosen by the host for every run
    assume (vcpl >= 16'(L) && q_max >= 3'd1 && q_max <= 3'd4 && n_vcycle != 0 && 32'(n_agenda) <= NAG);
    if (avvio) assume (!attivo && started && !rst);
    if (j_we) assume (stato == FERMO && !avvio);
  end
  // ---------------------------------------------------------------- the agenda
  logic [NAG-1:0][23:0] A; always_comb for (int e = 0; e < NAG; e++) A[e] = dut.ag[e];
  function automatic logic [LB-1:0] lot_(input logic [23:0] x); lot_ = x[16 +: LB]; endfunction
  always_comb begin
    arr = '0; sta = '0; lea = '0;
    for (int e = 0; e < NAG; e++) if (e < 32'(n_agenda)) begin
      if (A[e][22]) lea[lot_(A[e])] = 1'b1; else begin arr[lot_(A[e])] = 1'b1; sta[lot_(A[e])] = !A[e][23]; end
      assume (A[e][15:0] < vcpl && !(A[e][22] && A[e][23]) && 32'(A[e][21:16]) < NLOT);
      if (e > 0) assume (A[e][15:0] >= A[e-1][15:0]);
      for (int f = 0; f < e; f++) assume (lot_(A[e]) != lot_(A[f]) || A[e][22] != A[f][22]);
    end
    n_stato = '0; for (int l = 0; l < NLOT; l++) n_stato = n_stato + (LB+1)'(sta[l] && arr[l]);
  end
  // ---------------------------------------------------------------- what has happened since the start
  wire via = dut.via, fine = dut.via_fine;
  logic [7:0] per, closed;                           // periods emitted whole, Vcycles closed
  logic [NLOT-1:0][7:0] ent; logic [NLOT-1:0][7:0] emi, par, crd; logic [7:0] fer; logic [1:0][15:0] word; logic [31:0] j0;
  logic [NLOT-1:0] first_;                            // the first cycle of the lot is emitted now
  always_comb begin first_ = '0; for (int e = 0; e < NAG; e++) if (e < 32'(n_agenda) && A[e][22] && via && t == A[e][15:0]) first_[lot_(A[e])] = 1'b1; end
  logic [31:0] jq; always_ff @(posedge clk) jq <= j;
  wire closes = started && !rst && stato_q == CORSA && j != jq;
  wire [7:0] ap = 8'(j_ap - j0);
  wire [7:0] jp = 8'(j - j0);                        // Vcycles closed = number of the period being emitted, when via
  always_ff @(posedge clk) begin
    if (rst || prep_inizio) begin per <= '0; ent <= '0; fer <= '0; j0 <= j; end
    else begin
      if (via && fine) per <= per + 8'd1;
      if (pronto_v) ent[pronto_l] <= ent[pronto_l] + 8'd1;
      if (ferm_v) begin fer <= fer + 8'd1; word[ferm_k0] <= ferm_w; end
    end
    for (int l = 0; l < NLOT; l++) begin
      emi[l] <= rst ? '0 : emi[l] + 8'(first_[l]); par[l] <= rst ? '0 : par[l] + 8'(partito_v && partito_l == LB'(l)); crd[l] <= rst ? '0 : crd[l] + 8'(cred_v && cred_l == LB'(l));
    end
  end
  logic [15:0] nt; always_ff @(posedge clk) nt <= rst || prep_inizio ? 16'd0 : via ? (fine ? 16'd0 : t + 16'd1) : nt;     // cycle of the period to emit next
  assign ferm_k0 = j0[0] ^ fer[0];
  logic [DP+L-1:0][NLOT-1:0][7:0] emi_l; always_ff @(posedge clk) emi_l <= rst ? '0 : {emi_l[DP+L-2:0], emi};      // lots started, as raccolta knows them
  logic [DP+L:0] h_via, h_fine; logic [DP+L:0] h_cl;                                                              // [n]: n cycles ago
  always_comb begin h_via[0] = via; h_fine[0] = fine; h_cl[0] = dut.chiude; end
  always_ff @(posedge clk) begin h_via[DP+L:1] <= rst ? '0 : h_via[DP+L-1:0]; h_fine[DP+L:1] <= rst ? '0 : h_fine[DP+L-1:0]; h_cl[DP+L:1] <= rst ? '0 : h_cl[DP+L-1:0]; end
  always_comb begin
    if (pronto_v) assume (started && stato != FERMO && !prep_inizio && !(stato == PREP && prep_inizio) && arr[pronto_l] && ent[pronto_l] <= ap + (sta[pronto_l] ? 8'd0 : 8'd1) && !(sta[pronto_l] && stato == SCOLO && ent[pronto_l] >= jp));
    if (partito_v) assume (started && lea[partito_l] && par[partito_l] != emi[partito_l]);
    if (cred_v) assume (started && crd[cred_l] != par[cred_l]);
    if (ferm_v) assume (started && ha_fermata && stato != FERMO && !prep_inizio && fer <= ap + 8'd1);
    for (int l = 0; l < NLOT; l++) if (racc_vuota) assume (par[l] == emi_l[DP+L-1][l]);          // of what has landed
    assume (per < 8'd100);
`ifdef SHORT
    assume (vcpl <= 16'd4 && n_vcycle <= 32'd2);           // short runs: the end of a run and the start of the next one are reached much earlier
`endif
  end
  // ---------------------------------------------------------------- the rules
  wire [7:0] now = via && t == 0 && dut.da_chiudere ? jp + 8'd1 : jp;     // the first cycle of a period can go together with the closing of the one before
  logic [7:0] idle; logic ran;                         // cycles since the last one emitted
  always_ff @(posedge clk) begin idle <= rst || via || stato != CORSA ? 8'd0 : idle + 8'(idle != '1); ran <= !rst && stato == CORSA && (ran || via); end
  wire [23:0] W = A[we]; wire w_in = 32'(we) < 32'(n_agenda);
  logic all_in; always_comb begin                     // nothing to wait for, to close the run or for the next cycle to emit: cycle t of period per (ISA-v4 5.2, 5.4: only what has its deadline in the cycles up to t)
    all_in = 1'b1;
    for (int e = 0; e < NAG; e++) if (e < 32'(n_agenda)) begin
      if (A[e][22]) begin if (A[e][15:0] == t && 8'(emi[lot_(A[e])] - crd[lot_(A[e])]) >= 8'(q_max)) all_in = 1'b0; end
      else if (A[e][15:0] <= t && (A[e][23] ? !fermi && ent[lot_(A[e])] <= per : ent[lot_(A[e])] < per)) all_in = 1'b0;
    end
    if (per != jp && (32'(jp) + 32'd1 == n_vcycle || (ha_fermata && fer != jp && (word[j[0]] & maschera) != 0))) all_in = 1'b1;      // the run ends here: there is no next cycle to wait for
    if (ha_fermata && fer < per) all_in = 1'b0;
  end
  // the start and the end of a run, cycle by cycle
  logic rst_q; always_ff @(posedge clk) rst_q <= rst;
  logic jw_q; logic [31:0] jd_q, j_q, ja_q; always_ff @(posedge clk) begin jw_q <= j_we; jd_q <= j_wd; j_q <= j; ja_q <= j_ap; end
  logic pi_q, pf_q, pf_qq, at_q; logic [7:0] in_prep, in_scolo, scolo_q; logic [31:0] fatti_q;
  always_ff @(posedge clk) begin
    pi_q <= prep_inizio_d && !rst; pf_q <= prep_fine_d && !rst; pf_qq <= pf_q && !rst; at_q <= attivo_d && !rst; fatti_q <= rst ? '0 : fatti; scolo_q <= in_scolo;
    in_prep <= rst || stato != PREP ? 8'd0 : in_prep + 8'(in_prep != '1); in_scolo <= rst || stato != SCOLO ? 8'd0 : in_scolo + 8'(in_scolo != '1);
  end
  logic [7:0] ready; always_ff @(posedge clk) ready <= rst || stato != CORSA || !all_in || via ? 8'd0 : ready + 8'd1;
  logic [15:0] wq; logic rv_q, cf_q, all_q, all_state; always_ff @(posedge clk) begin wq <= word[j[0]]; rv_q <= racc_vuota; cf_q <= cons_ferma; all_state <= all_q; end
  always_comb begin all_q = 1'b1; for (int l = 0; l < NLOT; l++) if (arr[l] && sta[l] && ent[l] < jp) all_q = 1'b0; end
  always_comb if (started) begin
    if (via) begin
      a_state: assert (stato == CORSA);
      a_order: assert (t == nt && fine == (t == vcpl - 16'd1) && now == per);                      // cycle after cycle, period after period
      if (w_in && !W[22] && t >= W[15:0]) a_arrived: assert (W[23] ? fermi || ent[lot_(W)] > per : ent[lot_(W)] >= per);          // §5.2: the deadline
      if (w_in && W[22] && t == W[15:0]) a_credit: assert (8'(emi[lot_(W)] - crd[lot_(W)]) < 8'(q_max));                      // §5.4: never more than Q copies
      if (ran && idle != 0) a_pause: assert (idle >= 8'(HMAX > 1 ? HMAX : 1));                       // §5.3
    end else a_fine: assert (!fine);
    if (closes) begin
      a_close: assert (j == jq + 32'd1 && jp <= per && (!ha_fermata || fer >= jp));                  // emitted whole, and its stop word has come
      if (ha_fermata) a_word: assert (parola == wq);
      a_end: assert ((stato == SCOLO) == ((ha_fermata && (wq & maschera) != 0) || 32'(jp) == n_vcycle));
    end
    if (stato == FERMO && stato_q == SCOLO) a_drained: assert (rv_q && cf_q && all_state);            // every state lot of a closed Vcycle is in
    a_ap: assert (stato == FERMO || j - j_ap <= 32'd1);
    a_ready: assert (ready <= 8'(NAG) + 8'(HMAX) + 8'd4);                                             // it does not wait without a reason
    if (stato_q == SCOLO && 32'(scolo_q) >= DP + L + HMAX + 4 && rv_q && cf_q && all_state) a_stops: assert (stato == FERMO);      // it stops as soon as everything is in
    a_starts: assert ((stato != PREP || in_prep < 8'd4) && (!(stato == CORSA && stato_q == PREP) || in_prep == 8'd4) && prep_inizio == pi_q && prep_inizio == (stato == PREP && stato_q == FERMO) && pf_qq == (stato == CORSA && stato_q == PREP));      // 4 cycles of preparation; the cores see its first and its last one
    a_on: assert (attivo == at_q && (attivo || stato == FERMO) && (stato != FERMO || !attivo || stato_q != FERMO));
    if (!rst_q && stato_q == FERMO && stato == FERMO) a_host_j: assert (j == (jw_q ? jd_q : j_q) && j_ap == (jw_q ? jd_q : ja_q));      // while stopped, j is the last number written by the host (load, restore: ISA-v4 5.6)
    if (rst_q) a_zero: assert (stato == FERMO && j == 0 && j_ap == 0 && fatti == 0 && t == 0 && parola == 0);      // after the reset
    a_numbers: assert (fatti - fatti_q == 32'(closes) && v_n == 3'(par[wl] - crd[wl]));               // for the host
    a_delay: assert (av_d == h_via[DP-1] && fine_d == h_fine[DP-1] && j_ap_su == h_cl[DP]);           // to the cores
    a_land: assert (atterra == h_via[DP+L] && atterra_fine == h_fine[DP+L]);                         // to raccolta
    a_active: assert (attivo || stato == FERMO || stato == PREP);
`ifdef COVER
    c_wait: cover (via && ran && idle > 8'd5 && jp == 8'd1); c_two: cover (via && t == 0 && idle == 0 && ran && jp == 0 && dut.da_chiudere && ha_fermata); c_stop: cover (closes && stato == SCOLO && jp == 8'd1 && ha_fermata);
    c_again: cover (prep_inizio && emi[0] != crd[0]); c_early: cover (via && ran && fer > per); c_late_in: cover (stato == SCOLO && pronto_v && !pronto_stato);
    c_drained: cover (stato == FERMO && stato_q == SCOLO && n_stato != 0);
    c_second: cover (via && emi[0] == 8'd2 && par[0] == 8'd2 && per == 0); c_vuota: cover (stato == SCOLO && !racc_vuota && par[0] != emi_l[DP+L-1][0]);
`endif
  end
`ifdef IND
  // ---------------------------------------------------------------- what is always true inside the module: with these the rules hold for any number of cycles
  localparam int NS = DP + L + HMAX + 4;
  wire live = (stato == PREP && dut.pcnt != 0) || stato == CORSA, busy = stato == CORSA || stato == SCOLO;
  logic [NLOT-1:0][7:0] out; always_comb for (int l = 0; l < NLOT; l++) out[l] = emi[l] - crd[l];
  wire [7:0] el = 8'(NS) - 8'(dut.s_cnt);               // cycles since the run began to close
  logic signed [LB+3:0] owed; always_comb begin owed = '0; for (int l = 0; l < NLOT; l++) if (arr[l] && sta[l]) owed = owed + $signed((LB+4)'(jp - ent[l])); end
  function automatic logic [7:0] pass(input int e); pass = per + 8'(dut.avanti) + 8'(32'(dut.ia) > e); endfunction       // times that the agenda has gone past entry e in this run
  always_comb if (started) begin
    i_prep: assert (stato != PREP || (dut.pcnt <= 16'd3 && 16'(in_prep) == dut.pcnt));
    i_quasi: assert (dut.quasi == (stato == PREP && dut.pcnt == 16'd2) && pf_q == (stato == PREP && dut.pcnt == 16'd3));
    if (stato != SCOLO) i_out: assert (in_scolo == 0 || stato_q == SCOLO);
    if (stato == PREP && dut.pcnt != 0) i_fresh: assert (per == 0 && j == j0 && j_ap == j && t == 0 && nt == 0 && !dut.da_chiudere && dut.n_corsa == 0 && dut.r_j == 0);
    if (stato == PREP || stato == FERMO) i_still: assert (dut.r_j == 0 && j_ap == j && par == emi);
    if (busy) begin
      i_count: assert ((dut.r_j == 0 || j != j0) && dut.n_corsa == j - j0 && j - j0 <= 32'd100 && per == jp + 8'(dut.da_chiudere) && nt == t && t < vcpl && (!dut.da_chiudere || t == 0));
      i_closed: assert (stato == CORSA ? j - j0 < n_vcycle : !dut.da_chiudere && j != j0);
      if (stato == CORSA) for (int i = 0; i < DP; i++) if (dut.r_j[i]) assert (32'(t) <= i + 1 && (!dut.da_chiudere || i >= 2));
      if (stato == SCOLO) begin
        i_scolo: assert (32'(dut.s_cnt) <= NS && (32'(in_scolo) >= NS ? dut.s_cnt == 0 : 32'(dut.s_cnt) == NS - 32'(in_scolo)));
        for (int i = 0; i < DP; i++) if (i < 32'(el)) assert (!dut.r_j[i]);
        for (int i = 0; i < DP + L; i++) if (i < 32'(el)) assert (emi_l[i] == emi);
      end
    end
    i_onehot: assert ($onehot0(dut.r_j) && j - j_ap == 32'(dut.r_j != 0));
    for (int i = 0; i < DP + L; i++) assert (dut.r_via[i] == h_via[i+1] && dut.r_fine[i] == h_fine[i+1] && (!h_fine[i+1] || h_via[i+1]));
    for (int i = 0; i < DP; i++) assert (dut.r_j[i] == h_cl[i+1]);
    i_voce: assert (dut.voce == A[dut.ia] || n_agenda == 0 || !live);
    for (int l = 0; l < NLOT; l++) assert (dut.viaggio[l] == 3'(par[l] - crd[l]) && 8'(par[l] - crd[l]) <= out[l] && out[l] <= 8'(q_max));
    if (stato == CORSA) begin
      i_pause: assert (32'(dut.p_cnt) <= dut.PAUSA && (!ran || (dut.in_pausa == (idle != 0) && (!dut.in_pausa || 32'(idle) + 32'(dut.p_cnt) >= dut.PAUSA + 1))));
      i_wait: assert (32'(ready) <= (dut.avanti != 0 ? 32'(n_agenda) : 32'(dut.ia)) + (dut.in_pausa ? dut.PAUSA - 32'(dut.p_cnt) : 0));      // every cycle of waiting looks at one more entry, or is a pause
    end
    if (live) begin
      i_agenda: assert (dut.avanti <= 2'd2 && (n_agenda != 0 ? 32'(dut.ia) < 32'(n_agenda) : dut.avanti == 0));
      i_first: assert (n_agenda == 0 || dut.primo_giro == (per + 8'(dut.avanti) == 0));
      if (n_agenda != 0 && dut.avanti == 0) i_place: assert (t <= A[dut.ia][15:0]);
      for (int e = 0; e < NAG; e++) if (e < 32'(n_agenda)) begin
        if (A[e][22]) assert (dut.occupati[lot_(A[e])] <= q_max && 8'(dut.occupati[lot_(A[e])]) + 8'(t > A[e][15:0]) == out[lot_(A[e])] + 8'(dut.avanti) + 8'(32'(dut.ia) > e));
        else if (A[e][23]) begin if (!fermi) assert (8'(dut.pronti[lot_(A[e])]) == ent[lot_(A[e])] - pass(e)); end
        else assert (8'(dut.pronti[lot_(A[e])]) == ent[lot_(A[e])] - (pass(e) == 0 ? 8'd0 : pass(e) - 8'd1));
      end
      if (ha_fermata) begin
        i_words: assert (8'(fer - jp) <= 8'd2 && dut.f_v[j[0]] == (fer != jp) && dut.f_v[!j[0]] == (8'(fer - jp) == 8'd2));
        for (int b = 0; b < 2; b++) if (dut.f_v[b]) assert (dut.f_w[b] == word[b] && dut.f_ferma[b] == ((word[b] & maschera) != 0));
      end
    end
    if (live || busy) begin
      for (int l = 0; l < NLOT; l++) if (arr[l] && sta[l]) assert (8'(ent[l] + 8'd1 - jp) <= (stato == SCOLO ? 8'd1 : 8'd2));
      for (int l = 0; l < NLOT; l++) if (arr[l] && !sta[l]) assert (ent[l] <= ap + 8'd2);
      i_owed: assert (dut.attesi == owed);
    end
  end
`endif
endmodule
