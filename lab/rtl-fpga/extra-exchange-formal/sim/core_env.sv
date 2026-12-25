// The assumptions of passo_props.sv, raccolta_props.sv and consegna_props.sv, written as checks and bound to the three modules inside the whole machine of the
// core v4, while its own random tests run (run_core_env.py). An assumption which the real machine breaks is too narrow: the proof would not cover that case.
// For every rule: how many times it was looked at, and how many times it was broken. Sizes are those of the machine, not the small ones of the proofs.
// The rules (run_core_env.py reads this list):
//#passo 0 the start comes only when the engine is still
//#passo 1 the agenda is in order of cycle, one entry per lot
//#passo 2 the period has at least L cycles, 1-4 copies, at least one Vcycle
//#passo 3 the number of state lots is that of the agenda
//#passo 4 j is written only when stopped
//#passo 5 the registers of the run do not change while it runs
//#passo 6 a lot enters only after the preparation, and is one of the agenda
//#passo 7 a state lot of k from period k on, an input lot from period k - 1 on
//#passo 8 a lot leaves only after its first cycle has been emitted
//#passo 9 a credit comes back only after its lot has left
//#passo 10 a stop word comes only after the preparation
//#passo 11 the stop words come in order, that of k from period k - 1 on
//#passo 12 while the run closes, no state lot of a Vcycle after the last one
//#passo 13 `vuota` of raccolta says no while a lot whose cycles have landed has not left
//#passo late_in (not a rule) input lots which entered while the run was closing
//#passo early_stop (not a rule) stop words which came before the first cycle of their period
//#raccolta 0 no more steps than the table holds, 1-4 copies
//#raccolta 1 the places of the lots which leave are inside the memory and apart
//#raccolta 2 run number, copies and steps do not change from the preparation to the last step done
//#raccolta 3 cycles land only after a start
//#raccolta 4 the steps are not more than the cycles of the period
//#raccolta 5 a lot starts again only when one of its places is free
//#raccolta 6 a step names a lot which exists
//#raccolta 7 from the start of the first step which reads it, the head of a queue changes only after a pop
//#raccolta 8 in a step: a row of its lot, cores which exist, each core and each word once
//#raccolta 9 a preparation comes only when the steps of the run before are done
//#raccolta 10 the steps are in order of cycle, and every step has its cycle in the period
//#raccolta 11 in a period every lot starts once and ends with its last step
//#raccolta 12 a word of a copy is written once
//#raccolta runs (not a rule) runs
//#raccolta runs_without_steps (not a rule) runs of an FPGA which sends nothing
//#raccolta runs_with_lines_left (not a rule) runs prepared with lines of the run before still going out
//#consegna 0 the state goes 0, 1, 2, 3, 0, and from 3 to 0 only when nothing is being written
//#consegna 1 the run number changes only while stopped, with the start or with no lot inside or on its way
//#consegna 2 j moves only when not stopped
//#consegna 3 j moves by one, announced; the copies do not change during a run
//#consegna 4 the lines of a lot come in order, up to the last
//#consegna 5 the lines of a lot have one run number and one k
//#consegna 6 never more copies than the places
//#consegna 7 the tables of the lots which come are well formed
//#consegna 8 every lot which comes has its own number and sender
//#consegna 9 in a step: a row of its lot, cores which exist, each core once
//#consegna number_alone (not a rule) run numbers written without a start
//#consegna resets (not a rule) resets
//#consegna resets_shorter_than_3 (not a rule) resets of 1 or 2 cycles
`define RULE(N, C) begin seen[N]++; if (!(C)) broken[N]++; end

module passo_env #(parameter int L = 14, parameter int DP = 2, parameter int NLOT = 64, parameter int NAG = 256) (
  input logic clk, rst, avvio, fermi, ha_fermata, j_we, pronto_v, pronto_stato, partito_v, cred_v, ferm_v, ferm_k0, racc_vuota, attivo, prep_inizio, via, via_fine,
  input logic [15:0] vcpl, maschera, t, input logic [31:0] n_vcycle, j, j_ap, input logic [2:0] q_max, input logic [$clog2(NAG):0] n_agenda, input logic [$clog2(NLOT):0] n_stato,
  input logic [$clog2(NLOT)-1:0] pronto_l, partito_l, cred_l, input logic [1:0] stato, input logic [23:0] ag [0:NAG-1]
);
  localparam int LB = $clog2(NLOT);
  localparam logic [1:0] FERMO = 0, SCOLO = 3;
  int seen [0:19], broken [0:19];
  logic [NLOT-1:0] arr = '0, sta = '0, lea = '0;
  int ent [NLOT], emi [NLOT], par [NLOT], crd [NLOT]; int per, fer; logic [31:0] j0; logic [1:0] sq = 0; logic aq = 0;
  logic [15:0] vq, mq; logic [31:0] nq; logic [2:0] qq; logic [$clog2(NAG):0] aaq; logic fq, hq;
  int land [DP+L][NLOT];                          // lots started, as raccolta knows them: DP + L cycles later
  int unsigned late_in = 0, early_stop = 0;
  always_ff @(posedge clk) begin
    sq <= rst ? FERMO : stato; aq <= avvio; vq <= vcpl; mq <= maschera; nq <= n_vcycle; qq <= q_max; aaq <= n_agenda; fq <= fermi; hq <= ha_fermata;
    if (rst) begin per <= 0; fer <= 0; j0 <= j; for (int l = 0; l < NLOT; l++) begin ent[l] <= 0; emi[l] <= 0; par[l] <= 0; crd[l] <= 0; for (int i = 0; i < DP + L; i++) land[i][l] <= 0; end end
    else begin
      if (avvio) begin                            // the agenda is read here, once for every run
        automatic logic [NLOT-1:0] a = '0, s = '0, e = '0; automatic logic good = 1; automatic int n = 0;
        for (int i = 0; i < 32'(n_agenda); i++) begin
          automatic logic [23:0] x = ag[i]; automatic logic [LB-1:0] l = x[16 +: LB];
          if (x[15:0] >= vcpl || (x[22] && x[23]) || 32'(x[21:16]) >= NLOT || (i > 0 && x[15:0] < ag[i-1][15:0]) || (x[22] ? e[l] : a[l])) good = 0;
          if (x[22]) e[l] = 1; else begin a[l] = 1; s[l] = !x[23]; n += 32'(!x[23]); end
        end
        arr <= a; sta <= s; lea <= e;
        `RULE(0, !attivo)
        `RULE(1, good)
        `RULE(2, vcpl >= 16'(L) && q_max >= 1 && q_max <= 4 && n_vcycle != 0 && 32'(n_agenda) <= NAG)
        `RULE(3, 32'(n_stato) == n)
      end
      if (j_we) `RULE(4, stato == FERMO && !avvio)
      if (!(stato == FERMO && sq == FERMO)) `RULE(5, vcpl == vq && maschera == mq && n_vcycle == nq && q_max == qq && n_agenda == aaq && fermi == fq && ha_fermata == hq)
      if (pronto_v) begin
        `RULE(6, stato != FERMO && !prep_inizio && arr[pronto_l] && pronto_stato == sta[pronto_l])
        `RULE(7, ent[pronto_l] <= int'(j_ap - j0) + 32'(!sta[pronto_l]))
        if (stato == SCOLO && pronto_stato) `RULE(12, ent[pronto_l] < int'(j - j0))
        if (stato == SCOLO && !pronto_stato) late_in <= late_in + 1;
      end
      for (int l = 0; l < NLOT; l++) begin land[0][l] <= emi[l]; for (int i = 1; i < DP + L; i++) land[i][l] <= land[i-1][l]; end
      if (racc_vuota) begin
        automatic logic good = 1;
        for (int l = 0; l < NLOT; l++) if (par[l] != land[DP+L-1][l]) good = 0;
        `RULE(13, good)
      end
      if (partito_v) `RULE(8, lea[partito_l] && par[partito_l] != emi[partito_l])
      if (cred_v) `RULE(9, crd[cred_l] != par[cred_l])
      if (ferm_v) begin
        `RULE(10, ha_fermata && stato != FERMO && !prep_inizio)
        `RULE(11, fer <= int'(j_ap - j0) + 1 && ferm_k0 == (j0[0] ^ fer[0]))
        if (fer > per || (fer == per && t == 0 && !via)) early_stop <= early_stop + 1;
      end
      if (prep_inizio) begin per <= 0; fer <= 0; j0 <= j; for (int l = 0; l < NLOT; l++) ent[l] <= 0; end
      else begin
        if (via_fine) per <= per + 1;
        if (pronto_v) ent[pronto_l] <= ent[pronto_l] + 1;
        if (ferm_v) fer <= fer + 1;
      end
      if (via) for (int i = 0; i < 32'(n_agenda); i++) if (ag[i][22] && ag[i][15:0] == t) emi[ag[i][16 +: LB]] <= emi[ag[i][16 +: LB]] + 1;
      if (partito_v) par[partito_l] <= par[partito_l] + 1;
      if (cred_v) crd[cred_l] <= crd[cred_l] + 1;
    end
  end
  int fd;
  final begin fd = $fopen(`ENV_FILE, "a");
    for (int i = 0; i < 14; i++) $fdisplay(fd, "ENV passo %0d %0d %0d", i, seen[i], broken[i]);
    $fdisplay(fd, "ENV passo late_in %0d 0", late_in); $fdisplay(fd, "ENV passo early_stop %0d 0", early_stop);
  $fclose(fd); end
endmodule

module raccolta_env #(parameter int N = 9, parameter int CN = 8, parameter int NLOT = 64, parameter int NRAC = 4096, parameter int NRIGHE = 1024) (
  input logic clk, rst, prep_inizio, atterra, atterra_fine, parte, tx_v, tx_pronto, tx_ultima, m_en, input logic [15:0] corsa, input logic [$clog2(NRAC):0] n_passi, input logic [2:0] q_max,
  input logic [15:0] x_testa [N], input logic [N-1:0] x_togli, input logic [$clog2(NLOT)-1:0] fl_lotto, p_lotto, input logic p_ultimo, input logic [23:0] d_forma [0:NLOT-1], input logic [7:0] p_riga, input logic [18*CN-1:0] lanes, input logic vuota, dp_we, last_step, input logic [15:0] p_quando, input logic [$clog2(NLOT):0] dp_wa
);
  int seen [0:19], broken [0:19]; int out [NLOT]; logic [NLOT-1:0] open_ = '0; logic run = 0; int land = 0; logic [15:0] cq; int runs = 0, none = 0, left = 0; logic [NLOT-1:0] used = '0; logic [2:0] qq; logic [$clog2(NRAC):0] nq;
  logic [15:0] hq [N]; logic [N-1:0] popq = '1, goodq = '0; logic [$clog2(NLOT)-1:0] tx_l; int asked [N], popped [N], rd [N];     // places of the queue: asked to pop, popped, last one read
  logic [31:0] wr [NLOT][256]; logic [NLOT-1:0] ended; logic first = 1; logic [15:0] wq; int len = 0;      // words written of the copy being filled; lots which have ended in this period
  always_ff @(posedge clk) begin
    cq <= corsa; qq <= q_max; nq <= n_passi; hq <= x_testa; popq <= rst ? '1 : x_togli;
    if (m_en) tx_l <= fl_lotto;
    if (dp_we && !dp_wa[0]) used[dp_wa[$clog2(NLOT):1]] <= 1'b0;                 // a table just written: the lot has not left yet
    if (rst) begin run <= 0; land <= 0; open_ <= '0; goodq <= '0; for (int l = 0; l < NLOT; l++) out[l] <= 0; for (int n = 0; n < N; n++) begin asked[n] <= 0; popped[n] <= 0; rd[n] <= -1; end end
    else begin
      if (prep_inizio) begin
        run <= 1; land <= 0; len <= 0; first <= 1; runs <= runs + 1; none <= none + 32'(n_passi == 0); left <= left + 32'(tx_v);
        `RULE(9, !run || (vuota && land == 0 && !atterra))
        `RULE(0, 32'(n_passi) <= NRAC && q_max >= 1 && q_max <= 4)
      end
      if (run && !prep_inizio && !(vuota && land == 0)) `RULE(2, corsa == cq && q_max == qq && n_passi == nq)
      if (atterra) begin
        `RULE(3, run)
        land <= atterra_fine ? 0 : land + 1; if (atterra_fine) len <= land + 1;
        if (atterra_fine) `RULE(4, 32'(n_passi) <= land + 1)
      end
      if (parte) begin
        if (!open_[p_lotto]) `RULE(5, out[p_lotto] < 32'(q_max))
        `RULE(6, d_forma[p_lotto][23:16] != 0)
        open_[p_lotto] <= !p_ultimo; used[p_lotto] <= 1'b1;
        if (!used[p_lotto]) begin                 // places of the lots which leave: inside the memory, one apart from the other
          automatic logic good = 32'(d_forma[p_lotto][15:0]) + 32'(d_forma[p_lotto][23:16]) * 32'(q_max) <= NRIGHE;
          for (int m = 0; m < NLOT; m++) if (used[m] && 32'(d_forma[p_lotto][15:0]) + 32'(d_forma[p_lotto][23:16]) * 32'(q_max) > 32'(d_forma[m][15:0])
                                             && 32'(d_forma[m][15:0]) + 32'(d_forma[m][23:16]) * 32'(q_max) > 32'(d_forma[p_lotto][15:0])) good = 0;
          `RULE(1, good)
        end
        begin
          automatic logic good = p_riga < d_forma[p_lotto][23:16];
          for (int i = 0; i < CN; i++) if (lanes[18*i]) begin
            if (32'(lanes[18*i+1 +: 11]) >= N) good = 0;
            for (int k = 0; k < i; k++) if (lanes[18*k] && (lanes[18*k+1 +: 11] == lanes[18*i+1 +: 11] || lanes[18*k+13 +: 5] == lanes[18*i+13 +: 5])) good = 0;
          end
          `RULE(8, good)
        end
        `RULE(10, (first || p_quando >= wq) && (len == 0 || 32'(p_quando) < len))
        first <= last_step; wq <= p_quando;
        begin
          automatic logic [NLOT-1:0] o = open_, e = first ? '0 : ended;
          automatic logic good = !e[p_lotto];
          o[p_lotto] = !p_ultimo; e[p_lotto] = p_ultimo;
          `RULE(11, good && (!last_step || o == '0))
          ended <= e;
        end
        begin
          automatic logic [31:0] w = '0;
          for (int i = 0; i < CN; i++) if (lanes[18*i]) w[lanes[18*i+13 +: 5]] = 1;
          if (!open_[p_lotto]) for (int r = 0; r < 256; r++) wr[p_lotto][r] = '0;
          `RULE(12, (wr[p_lotto][p_riga] & w) == '0)
          wr[p_lotto][p_riga] = wr[p_lotto][p_riga] | w;
        end
      end
      for (int l = 0; l < NLOT; l++) out[l] <= out[l] + 32'(parte && 32'(p_lotto) == l && !open_[l]) - 32'(tx_v && tx_pronto && tx_ultima && 32'(tx_l) == l);
      begin
        automatic logic good = 1;
        for (int n = 0; n < N; n++) begin
          automatic logic reads = 0, asks = 0;
          for (int i = 0; i < CN; i++) if (parte && lanes[18*i] && 32'(lanes[18*i+1 +: 11]) == n) begin reads = 1; asks = lanes[18*i+12]; end
          if (goodq[n] && !popq[n] && x_testa[n] != hq[n]) good = 0;
          goodq[n] <= reads || rd[n] >= popped[n];
          if (reads) rd[n] <= asked[n];
          asked[n] <= asked[n] + 32'(asks); popped[n] <= popped[n] + 32'(x_togli[n]);
        end
        `RULE(7, good)
      end
    end
  end
  int fd;
  final begin fd = $fopen(`ENV_FILE, "a"); for (int i = 0; i < 13; i++) $fdisplay(fd, "ENV raccolta %0d %0d %0d", i, seen[i], broken[i]); $fdisplay(fd, "ENV raccolta runs %0d 0", runs); $fdisplay(fd, "ENV raccolta runs_without_steps %0d 0", none); $fdisplay(fd, "ENV raccolta runs_with_lines_left %0d 0", left); $fclose(fd); end
endmodule

module consegna_env #(parameter int N = 9, parameter int CN = 8, parameter int NLOT = 64, parameter int NCON = 4096, parameter int NRIGHE = 1024, localparam int LB = $clog2(NLOT)) (
  input logic clk, rst, j_ap_su, rx_v, rx_ultima, cr_v, cr_pronto, ferma, da_we, tc_we, input logic [1:0] stato, input logic [15:0] corsa, rx_lotto, rx_corsa, cr_lotto, input logic [31:0] j_ap, rx_k,
  input logic [2:0] q_max, input logic [7:0] rx_riga, cr_a, input logic [59:0] d_forma [0:NLOT-1], input logic [23:0] d_capo [0:NLOT-1], input logic [$clog2(NLOT):0] da_wa,
  input logic step_v, input logic [LB-1:0] step_l, input logic [10+28*CN-1:0] step
);
  localparam logic [1:0] FERMO = 0, SCOLO = 3; logic [NLOT-1:0] used = '0; int alone = 0, held;
  int seen [0:19], broken [0:19]; int nx [NLOT], own [NLOT]; logic [15:0] ac [NLOT]; logic [31:0] ak [NLOT], jq; logic [1:0] sq = 0; logic suq = 0, feq = 0, rq = 1; logic [15:0] cq; logic [2:0] qq;
  always_comb begin held = 0; for (int l = 0; l < NLOT; l++) held += own[l]; end
  int long_rst = 0, resets = 0, short_rst = 0;
  wire [LB-1:0] rl = rx_lotto[LB-1:0];
  always_ff @(posedge clk) begin
    sq <= stato; suq <= j_ap_su; feq <= ferma; jq <= j_ap; cq <= corsa; rq <= rst; qq <= q_max;
    long_rst <= rst ? long_rst + 1 : 0;
    if (rq && !rst) begin resets <= resets + 1; short_rst <= short_rst + 32'(long_rst < 3); end
    if (da_we) used[da_wa[LB:1]] <= 1'b0;                                        // a table just written: the lot has not come yet
    if (rst) for (int l = 0; l < NLOT; l++) begin nx[l] <= 0; own[l] <= 0; end
    else if (!rq) begin
      `RULE(0, stato == sq || (stato == sq + 2'd1 && (sq != SCOLO || feq)))
      if (corsa != cq) begin `RULE(1, sq == FERMO && (stato == 2'd1 || held == 0)) alone <= alone + 32'(stato != 2'd1); end
      if (j_ap_su) `RULE(2, stato != FERMO)
      if (sq != FERMO) `RULE(3, j_ap == jq + 32'(suq) && q_max == qq)
      if (rx_v) begin
        `RULE(4, 32'(rx_lotto) < NLOT && 32'(rx_riga) == nx[rl] && rx_ultima == (10'(rx_riga) + 10'd1 == d_forma[rl][27:18]))
        if (rx_riga != 0) `RULE(5, rx_corsa == ac[rl] && rx_k == ak[rl])
        if (rx_riga == 0) `RULE(6, own[rl] < 32'(q_max))
        nx[rl] <= rx_ultima ? 0 : 32'(rx_riga) + 1; ac[rl] <= rx_corsa; ak[rl] <= rx_k;
      end
      for (int l = 0; l < NLOT; l++) own[l] <= own[l] + 32'(rx_v && 32'(rl) == l && rx_riga == 0) - 32'(cr_v && cr_pronto && d_forma[l][27:18] != 0 && {cr_lotto, cr_a} == d_capo[l]);
      if (rx_v && !used[rl]) begin                // the tables, when a lot comes for the first time
        automatic logic [59:0] f = d_forma[rl];
        automatic logic good = f[1:0] != 2'd3 && f[27:18] != 0 && 32'(f[17:2]) + 32'(f[27:18]) * 32'(q_max) <= NRIGHE && 32'(f[43:28]) + 32'(f[59:44]) <= NCON, one = 1;
        if (f[1:0] == 2'd2 && (f[59:44] != 0 || f[27:18] != 10'd1)) good = 0;
        for (int m = 0; m < NLOT; m++) if (used[m]) begin
          if (d_capo[rl] == d_capo[m]) one = 0;
          if (32'(f[17:2]) + 32'(f[27:18]) * 32'(q_max) > 32'(d_forma[m][17:2]) && 32'(d_forma[m][17:2]) + 32'(d_forma[m][27:18]) * 32'(q_max) > 32'(f[17:2])) good = 0;
        end
        `RULE(7, good)
        `RULE(8, one)
        used[rl] <= 1'b1;
      end
      if (step_v) begin
        automatic logic good = step[9:0] < d_forma[step_l][27:18];
        for (int i = 0; i < CN; i++) if (step[10+28*i]) begin
          if (32'(step[11+28*i +: 11]) >= N) good = 0;
          for (int k = 0; k < i; k++) if (step[10+28*k] && step[11+28*k +: 11] == step[11+28*i +: 11]) good = 0;
        end
        `RULE(9, good)
      end
    end
  end
  int fd;
  final begin fd = $fopen(`ENV_FILE, "a"); for (int i = 0; i < 10; i++) $fdisplay(fd, "ENV consegna %0d %0d %0d", i, seen[i], broken[i]); $fdisplay(fd, "ENV consegna number_alone %0d 0", alone); $fdisplay(fd, "ENV consegna resets %0d 0", resets); $fdisplay(fd, "ENV consegna resets_shorter_than_3 %0d 0", short_rst); $fclose(fd); end
endmodule

bind fnx4_passo passo_env #(.L(L), .DP(DP), .NLOT(NLOT), .NAG(NAG)) env (.*);
bind fnx4_raccolta raccolta_env #(.N(N), .CN(CN), .NLOT(NLOT), .NRAC(NRAC), .NRIGHE(NRIGHE)) env (.*, .lanes(pu[33 +: 18*CN]), .last_step(finale));
bind fnx4_consegna consegna_env #(.N(N), .CN(CN), .NLOT(NLOT), .NCON(NCON), .NRIGHE(NRIGHE)) env (.*, .step_v(e1.v && !e1.ferm && !e1.vuoto), .step_l(e1.l), .step(pu[0 +: 10+28*CN]));
