// fnx4_consegna, original file with small sizes: lines which arrive -> places of the lot -> cassettes, or thrown away; credits. Contract: ISA-v4 §5.1, §5.2, §5.6.
// Environment: tables loaded before and well formed; the lines of one lot come in order, 0 to the last, lines of different lots can mix; a sender has at most Q copies of a lot
// between its first line and its credit; the run number changes only together with the start (state 0 -> 1); state 3 -> 0 only when `ferma`; j moves by one, announced by j_ap_su,
// or is written while stopped.
// The run number can also be written while stopped without a start (load, restore: ISA-v4 §5.6), when no lot is on its way or inside. The tables of a lot which never comes can hold anything.
module consegna_props #(
  parameter int N = 2, parameter int CN = 2, parameter int DT = 1, parameter int NLOT = 2, parameter int NCON = 4, parameter int NRIGHE = 8
) (
  input logic clk, rst, j_ap_su, rx_v, cr_pronto, pick, input logic [1:0] stato, input logic [15:0] corsa, input logic [31:0] j_ap, input logic [2:0] q_max,
  input logic [15:0] rx_lotto, rx_corsa, input logic [31:0] rx_k, input logic [7:0] rx_riga, input logic rx_ultima, input logic [511:0] rx_d,
  input logic [$clog2(NCON)-1:0] ws, input logic wi, wn, input logic [NLOT-1:0] used, input logic [$clog2(NLOT)-1:0] wl
);
  localparam int LB = $clog2(NLOT), RB = $clog2(NCON), HB = $clog2(NRIGHE);
  localparam logic [1:0] FERMO = 0, SCOLO = 3, T_STATO = 0, T_FERMATA = 2;
  logic [N-1:0] cw_v; logic [11:0] cw_a [N]; logic [15:0] cw_d [N]; logic pronto_v, pronto_stato, ferm_v, ferm_k0, ferma, e_arrivo, cr_v; logic [LB-1:0] pronto_l; logic [15:0] ferm_w, cr_lotto; logic [7:0] cr_a;
  fnx4_consegna #(.N(N), .CN(CN), .DT(DT), .NLOT(NLOT), .NCON(NCON), .NRIGHE(NRIGHE)) dut (.*, .tc_we(1'b0), .tc_wa('0), .tc_wd('0), .da_we(1'b0), .da_wa('0), .da_wd('0));
  logic started = 1'b0; logic [2:0] q_q; logic [RB-1:0] ws_q; logic wi_q, wn_q; logic [LB-1:0] wl_q; logic [NLOT-1:0] used_q;
  logic [1:0] rc = 2'd0;            // the reset lasts 3 cycles: with 1 or 2 a word can still be written just after it (e2_cv, e3_cv have no reset)
  always_ff @(posedge clk) begin rc <= rc + 2'(rc != 2'd3); started <= rc >= 2'd2; q_q <= q_max; ws_q <= ws; wi_q <= wi; wn_q <= wn; wl_q <= wl; used_q <= used; end

  // ---------------------------------------------------------------- tables
  logic [NLOT-1:0][1:0] tipo; logic [NLOT-1:0][15:0] base, passi; logic [NLOT-1:0][9:0] rows; logic [NLOT-1:0][15:0] primo;
  always_comb for (int l = 0; l < NLOT; l++) begin {passi[l], primo[l], rows[l], base[l], tipo[l]} = dut.d_forma[l]; end
  wire [LB-1:0] rl = rx_lotto[LB-1:0];
  logic [NCON-1:0][9:0] trow; logic [NCON-1:0][CN-1:0][27:0] lane;        // {parola, posto, core, v}
  for (genvar s = 0; s < NCON; s++) begin : tab
    wire [127:0] w = {dut.g_tc[1].tc[s], dut.g_tc[0].tc[s]};
    assign trow[s] = w[9:0]; assign lane[s] = w[10 +: 28*CN];
  end
  logic [NCON-1:0] step_used; always_comb for (int s = 0; s < NCON; s++) begin step_used[s] = 1'b0; for (int l = 0; l < NLOT; l++) if (used[l] && s >= 32'(primo[l]) && s < 32'(primo[l]) + 32'(passi[l])) step_used[s] = 1'b1; end
  always_comb begin
    assume (rst == !started && q_max >= 3'd1 && q_max <= 3'd4);
    if (started) assume (q_max == q_q && ws == ws_q && wi == wi_q && wn == wn_q && wl == wl_q && used == used_q);
    for (int l = 0; l < NLOT; l++) if (used[l]) begin
      assume (tipo[l] != 2'd3 && rows[l] >= 10'd1 && 32'(base[l]) + 32'(rows[l]) * 32'(q_max) <= NRIGHE && 32'(primo[l]) + 32'(passi[l]) <= NCON);
      if (tipo[l] == T_FERMATA) assume (passi[l] == 0 && rows[l] == 10'd1);
      for (int m = 0; m < l; m++) if (used[m]) assume ((32'(base[l]) + 32'(rows[l]) * 32'(q_max) <= 32'(base[m]) || 32'(base[m]) + 32'(rows[m]) * 32'(q_max) <= 32'(base[l])) && dut.d_capo[l] != dut.d_capo[m]);
      if (!started) assume (dut.w_copia[l] == 0 && dut.r_copia[l] == 0 && dut.w_base[l] == HB'(base[l]) && dut.r_base[l] == HB'(base[l]));     // written together with d_forma
      for (int s = 0; s < NCON; s++) if (s >= 32'(primo[l]) && s < 32'(primo[l]) + 32'(passi[l])) assume (trow[s] < rows[l]);
    end
    for (int s = 0; s < NCON; s++) if (step_used[s]) begin
      for (int i = 0; i < CN; i++) for (int k = 0; k < i; k++) if (lane[s][i][0] && lane[s][k][0]) assume (lane[s][i][11:1] != lane[s][k][11:1]);   // one word per core in a step
      for (int i = 0; i < CN; i++) if (lane[s][i][0]) assume (32'(lane[s][i][11:1]) < N);
    end
  end

  logic [NLOT-1:0][7:0] nx; logic [NLOT-1:0][15:0] ac; logic [NLOT-1:0][31:0] ak; logic [NLOT-1:0][2:0] own;    // own: places taken
  // ---------------------------------------------------------------- the machine around: state, run, j
  logic [1:0] st_q; logic [15:0] c_q; logic [31:0] jq; logic su_q, fer_q;
  always_ff @(posedge clk) begin st_q <= stato; c_q <= corsa; jq <= j_ap; su_q <= j_ap_su; fer_q <= ferma; end
  always_comb if (!started) assume (stato == FERMO && !j_ap_su); else begin
    assume (stato == st_q || (stato == st_q + 2'd1 && (st_q != SCOLO || fer_q)));
    if (corsa != c_q) assume (st_q == FERMO && (stato == 2'd1 || own == 0));
    if (stato == FERMO) assume (!j_ap_su);
    if (st_q != FERMO) assume (j_ap == jq + 32'(su_q));
  end

  // ---------------------------------------------------------------- arrivals: every lot in order, at most Q copies from the first line to the credit
  wire gives = cr_v && cr_pronto;
  always_comb if (rx_v) begin
    assume (started && !rst && 32'(rx_lotto) < NLOT && used[rl] && rx_riga == nx[rl] && rx_ultima == (10'(rx_riga) + 10'd1 == rows[rl]));
    if (rx_riga != 0) assume (rx_corsa == ac[rl] && rx_k == ak[rl]); else assume (own[rl] < q_max);
  end
  function automatic logic credit_of(input logic [LB-1:0] l); credit_of = gives && used[l] && {cr_lotto, cr_a} == dut.d_capo[l]; endfunction
  always_ff @(posedge clk)
    if (rst) begin nx <= '0; own <= '0; end
    else begin
      if (rx_v) begin nx[rl] <= rx_ultima ? 8'd0 : rx_riga + 8'd1; ac[rl] <= rx_corsa; ak[rl] <= rx_k; end
      for (int l = 0; l < NLOT; l++) own[l] <= own[l] + 3'(rx_v && rl == LB'(l) && rx_riga == 0) - 3'(credit_of(LB'(l)));
    end

  // ---------------------------------------------------------------- one copy of lot wl followed, and in it the word of lane wi of step ws
  typedef enum logic [1:0] {NO, IN, HERE, GOING} w_t;
  w_t w; logic [15:0] tc_; logic [31:0] tk; logic [15:0] tv; logic [15:0] tw0; logic [2:0] bef, gone_n; logic [15:0] at;
  wire [27:0] wl_lane = lane[ws][wi];
  wire at_wl = rx_v && rl == wl, exits = dut.esce && dut.sl == wl;
  logic [2:0] whole;                                 // whole copies of wl which have not left yet
  logic i_f; always_ff @(posedge clk) i_f <= at_wl && rx_ultima && !rst;                     // counted one cycle later, as the module does
  always_ff @(posedge clk)
    if (rst) begin w <= NO; whole <= '0; at <= '0; bef <= '0; end
    else begin
      whole <= whole + 3'(at_wl && rx_ultima) - 3'(exits);
      if (at_wl && 10'(rx_riga) == trow[ws] && (w == IN || (w == NO && pick && rx_riga == 0))) tv <= rx_d[wl_lane[27:23]*16 +: 16];
      if (at_wl && rx_riga == 0 && w == NO && pick) begin w <= rx_ultima ? HERE : IN; tc_ <= rx_corsa; tk <= rx_k; bef <= whole - 3'(exits); tw0 <= rx_d[15:0]; end
      else if (w == IN || w == HERE) begin
        if (at_wl && rx_ultima && w == IN) w <= HERE;
        if (exits) begin bef <= bef - 3'd1; if (bef == 0) begin w <= dut.entra ? GOING : NO; at <= '0; end end
      end else if (w == GOING) begin at <= at + 16'd1; if (at == passi[wl] + 16'd8) w <= NO; end
    end
  wire now = exits && bef == 0 && w == HERE;
  wire [15:0] dc = tc_ - corsa; wire [31:0] dk = tk - j_ap;
  wire newer = !dc[15] && dc != 0, older = dc[15], open_ = dk[31] || dk == 0 || (dk == 1 && tipo[wl] != T_STATO);
  wire dead = older || stato == FERMO || (stato == SCOLO && tipo[wl] != T_STATO);
  // the step ws of that copy, if it has it, is written 5 + DT - 1 cycles after its turn: turn number at = ws - primo
  wire has = 16'(ws) >= primo[wl] && 16'(ws) < primo[wl] + passi[wl];
  wire turn = w == GOING && tipo[wl] != T_FERMATA && has && at == 16'(ws) - primo[wl] + 16'(DT) + 16'd3;
  wire [15:0] n_turn = passi[wl] == 0 ? 16'd1 : passi[wl];
  wire end_ = w == GOING && at == n_turn - 16'd1 + 16'(DT) + 16'd3;
  always_comb if (started) begin
    if (exits) a_exit_real: assert (whole != 0);
    if (exits && bef == 0 && w != NO && w != GOING) begin
      a_whole: assert (w == HERE);                                         // never before its last line has come
      if (dut.entra) a_enters: assert (dc == 0 && !dead && open_);          // §5.2: right run, state, copy no longer in use
      if (dut.butta) a_thrown: assert (!newer && dead);
      a_one_way: assert (dut.entra != dut.butta);
    end
    if (turn && wl_lane[0]) a_word: assert (cw_v[wl_lane[1]] && cw_a[wl_lane[1]] == {wl_lane[22:12], tk[0] ^ (tipo[wl] == T_STATO)} && cw_d[wl_lane[1]] == tv);
    if (end_ && tipo[wl] != T_FERMATA) a_ready: assert (pronto_v && pronto_l == wl && pronto_stato == (tipo[wl] == T_STATO) && !ferm_v);
    if (end_ && tipo[wl] == T_FERMATA) a_stop: assert (ferm_v && !pronto_v && ferm_k0 == tk[0] && ferm_w == tw0);
    if (stato == FERMO) a_quiet: assert (cw_v == 0 && !pronto_v && !ferm_v);                             // §5.2: stopped, nothing enters
  end
  // nothing else is written: a write, a `pronto` or a stop word at the end of the pipeline comes from a turn of a lot which entered
  localparam int PL = 4 + DT;
  logic [PL:1] v_t; logic [PL:1][15:0] v_s; logic [PL:1][LB-1:0] v_l; logic [LB-1:0] g_l; logic [15:0] g_i; logic going;
  always_ff @(posedge clk) begin
    if (rst) begin going <= 1'b0; v_t <= '0; end
    else begin
      if (dut.entra) begin going <= 1'b1; g_l <= dut.sl; g_i <= '0; end
      else if (going) begin g_i <= g_i + 16'd1; if (g_i + 16'd1 >= passi[g_l]) going <= 1'b0; end
      v_t <= {v_t[PL-1:1], going};
    end
    v_s <= {v_s[PL-1:1], g_i}; v_l <= {v_l[PL-1:1], g_l};
  end
  localparam int PO = 3 + DT;
  wire [LB-1:0] o_l = v_l[PO]; wire [15:0] o_s = v_s[PO]; wire o_plain = v_t[PO] && tipo[o_l] != T_FERMATA && passi[o_l] != 0;
  wire o_last = v_t[PO] && (passi[o_l] == 0 || o_s + 16'd1 == passi[o_l]);
  logic o_core; always_comb begin o_core = 1'b0; for (int i = 0; i < CN; i++) if (lane[RB'(primo[o_l] + o_s)][i][0] && lane[RB'(primo[o_l] + o_s)][i][11:1] == 11'(wn)) o_core = 1'b1; end
  always_comb if (started) begin
    a_only: assert (cw_v[wn] == (o_plain && o_core));
    a_ends: assert ((pronto_v || ferm_v) == o_last && !(pronto_v && ferm_v));
  end
  // ---------------------------------------------------------------- credits of wl: one for each copy which has left, when its last line has been read
  logic [3:0] owe; wire done_wl = (dut.butta && dut.sl == wl) || (o_last && o_l == wl);
  always_ff @(posedge clk) owe <= rst ? 4'd0 : owe + 4'(dut.butta && dut.sl == wl) + 4'(o_last && o_l == wl) - 4'(credit_of(wl));
  logic c_w; logic [23:0] c_was; always_ff @(posedge clk) begin c_w <= cr_v && !cr_pronto && !rst; c_was <= {cr_lotto, cr_a}; end
  always_comb if (started) begin
    if (credit_of(wl)) a_cr_owed: assert (owe != 0);
    if (cr_v) a_cr_known: assert ((used[0] && {cr_lotto, cr_a} == dut.d_capo[0]) || (used[1] && {cr_lotto, cr_a} == dut.d_capo[1]));
    if (c_w) a_cr_stable: assert (cr_v && {cr_lotto, cr_a} == c_was);
    a_places: assert (own[wl] <= q_max && 4'(whole) + owe <= 4'(own[wl]) && !e_arrivo);
  end
`ifdef TW
  // it does not block: a copy which may leave, first of its lot, leaves within TW cycles from the last change of state or j; a credit owed goes out within TC cycles in which it can
  logic [6:0] t_w, t_c;
  wire may = w == HERE && bef == 0 && (dead ? !newer : dc == 0 && open_);
  always_ff @(posedge clk) begin t_w <= rst || !may || now || stato != st_q || j_ap_su || su_q ? 7'd0 : t_w + 7'd1; t_c <= rst || owe == 0 || credit_of(wl) ? 7'd0 : t_c + 7'(cr_pronto || !cr_v); end
  always_comb if (started) begin a_t_leave: assert (t_w <= 7'(`TW)); a_t_credit: assert (t_c <= 7'(`TC)); end
`endif
`ifdef COVER
  logic jump = 1'b0; always_ff @(posedge clk) if (started && corsa != c_q && stato == FERMO) jump <= 1'b1;
  always_comb if (started) begin
    c_word: cover (turn && wl_lane[0] && trow[ws] == 10'd1 && tk == 32'd1); c_stop: cover (end_ && tipo[wl] == T_FERMATA); c_old: cover (exits && dut.butta && older && stato == 2'd2);
    c_wait: cover (w == HERE && dut.chiudi && dut.sl == wl && newer); c_copies: cover (own[wl] == 3'd2 && whole == 3'd2 && w == GOING); c_drain: cover (exits && stato == SCOLO && dut.butta && dc == 0);
    c_number: cover (now && dut.entra && jump); c_junk: cover (now && dut.entra && !used[~wl] && rows[~wl] == 0);
  end
`endif
`ifdef IND
  // ---------------------------------------------------------------- what is always true inside the module: with these the rules without the words hold for any number of cycles
  typedef enum logic [2:0] {SCEGLIE, LEGGE, GUARDA, DECIDE, CONSEGNA} f_t;
  function automatic logic [1:0] turn_(input logic [1:0] c, input logic [2:0] n); logic [3:0] x; x = 4'(c) + 4'(n); turn_ = 2'(x >= 4'(q_max) ? x - 4'(q_max) : x); endfunction      // place number, round the Q places
  function automatic logic last_(input logic [LB-1:0] l, input logic [15:0] i); last_ = passi[l] == 0 || i + 16'd1 == passi[l]; endfunction
  wire [2:0] fase = dut.fase; wire choosing = fase == LEGGE || fase == GUARDA || fase == DECIDE;
  wire [LB-1:0] sl = dut.sl;
  logic [PO:1] e_v, e_u, e_f, e_s, e_o, e_c; logic [PO:1][LB-1:0] e_l;           // the pipeline of the module, stage by stage: valid, last, stop, state, no words, copy, lot
  always_comb begin
    {e_v[1], e_u[1], e_f[1], e_o[1], e_s[1], e_c[1], e_l[1]} = dut.e1; {e_v[2], e_u[2], e_f[2], e_o[2], e_s[2], e_c[2], e_l[2]} = dut.e2; {e_v[3], e_u[3], e_f[3], e_o[3], e_s[3], e_c[3], e_l[3]} = dut.e3;
    for (int d = 1; d <= DT; d++) {e_v[3+d], e_u[3+d], e_f[3+d], e_o[3+d], e_s[3+d], e_c[3+d], e_l[3+d]} = dut.e4[d];
  end
  logic [NLOT-1:0][5:0] sum; always_comb for (int l = 0; l < NLOT; l++) begin                                  // where the places taken are
    sum[l] = 6'(nx[l] != 0) + 6'(dut.i_v && dut.i_ultima && dut.i_l == LB'(l)) + 6'(dut.quanti[l]) + 6'(fase == CONSEGNA && sl == LB'(l)) + 6'(dut.deve[l]) + 6'(cr_v && dut.cl == LB'(l));
    for (int d = 1; d <= PO; d++) sum[l] = sum[l] + 6'(e_v[d] && e_u[d] && e_l[d] == LB'(l));
  end
  logic [PO:3] core_; always_comb for (int d = 3; d <= PO; d++) begin                                           // the step at stage d has a word for core wn
    core_[d] = 1'b0; for (int i = 0; i < CN; i++) if (lane[RB'(primo[v_l[d]] + v_s[d])][i][0] && lane[RB'(primo[v_l[d]] + v_s[d])][i][11:1] == 11'(wn)) core_[d] = 1'b1;
    core_[d] = core_[d] && v_t[d] && passi[v_l[d]] != 0 && tipo[v_l[d]] != T_FERMATA;
  end
  wire i_mine = dut.i_v && dut.i_ultima && dut.i_l == wl;
  wire [47:0] c0 = dut.cosa[{sl, dut.r_copia[sl]}]; wire [15:0] xc = c0[47:32] - c_q; wire [31:0] xk = c0[31:0] - jq;
  wire [15:0] n_w = passi[wl] == 0 ? 16'd1 : passi[wl];
  wire [127:0] t_ip = {dut.g_tc[1].tc[RB'(primo[v_l[1]] + v_s[1])], dut.g_tc[0].tc[RB'(primo[v_l[1]] + v_s[1])]};
  always_comb i_rc: assert (started == (rc == 2'd3));
  always_comb if (!started) begin                        // during the reset: one register after the other becomes empty
    if (rc >= 2'd1) i_rst1: assert (!dut.i_v && fase == SCEGLIE && dut.quanti[0] == 0 && dut.quanti[1] == 0 && e_v == 0);
    if (rc >= 2'd2) i_rst2: assert (dut.e2_cv == 0);
  end
  always_comb if (started) begin
    i_past: assert (dut.stato_q == st_q && dut.j_su_q == su_q);
    for (int l = 0; l < NLOT; l++) begin
      assert (6'(own[l]) == sum[l] && own[l] <= q_max && (used[l] || own[l] == 0) && (nx[l] == 0 || 10'(nx[l]) < rows[l]));
      if (used[l]) assert (3'(dut.r_copia[l]) < q_max && 3'(dut.w_copia[l]) < q_max && dut.w_copia[l] == turn_(dut.r_copia[l], dut.quanti[l]));
    end
    i_phase: assert (fase <= CONSEGNA);
    if (choosing) i_chosen: assert (dut.quanti[sl] != 0);
    if (fase == GUARDA || fase == DECIDE) i_read: assert (dut.sc == c0);
    if (fase == DECIDE) i_compare: assert (dut.nuova == (!xc[15] && xc != 0) && dut.passata == xc[15] && dut.di_stato == (tipo[sl] == T_STATO) && dut.aperto == (xk[31] || xk == 0 || (xk == 1 && tipo[sl] != T_STATO)));
    i_going: assert ((fase == CONSEGNA) == going && (!going || (g_l == sl && (passi[sl] == 0 ? g_i == 0 && dut.restano == 16'd1 : g_i < passi[sl] && dut.restano == passi[sl] - g_i && dut.ip == RB'(primo[sl] + g_i))
                                && dut.c_ferm == (tipo[sl] == T_FERMATA) && dut.c_stato == (tipo[sl] == T_STATO) && dut.c_vuoto == (passi[sl] == 0))));
    for (int d = 1; d <= PO; d++) begin
      assert (e_v[d] == v_t[d]);
      if (v_t[d]) assert (used[v_l[d]] && e_l[d] == v_l[d] && e_u[d] == last_(v_l[d], v_s[d]) && e_f[d] == (tipo[v_l[d]] == T_FERMATA) && e_s[d] == (tipo[v_l[d]] == T_STATO) && e_o[d] == (passi[v_l[d]] == 0)
                          && (passi[v_l[d]] == 0 ? v_s[d] == 0 : v_s[d] < passi[v_l[d]]));
    end
    if (v_t[1] && passi[v_l[1]] != 0) i_table: assert (dut.pw[127:0] == t_ip);
    for (int i = 0; i < CN; i++) begin
      assert (dut.e2_cv[i] == (v_t[2] && passi[v_l[2]] != 0 && tipo[v_l[2]] != T_FERMATA && lane[RB'(primo[v_l[2]] + v_s[2])][i][0]));
      if (dut.e2_cv[i]) assert (dut.e2_core[i] == lane[RB'(primo[v_l[2]] + v_s[2])][i][11:1]);
      assert (dut.e3_cv[i] == (v_t[3] && passi[v_l[3]] != 0 && tipo[v_l[3]] != T_FERMATA && lane[RB'(primo[v_l[3]] + v_s[3])][i][0]));
      if (dut.e3_cv[i]) assert (dut.e3_core[i] == lane[RB'(primo[v_l[3]] + v_s[3])][i][11:1]);
    end
    for (int d = 1; d <= DT; d++) assert (dut.cv[d][wn] == core_[3+d] && (dut.cv[d] == 0 || e_v[3+d]));
    if (stato == FERMO) i_stopped: assert (!going && e_v == 0);
    if (cr_v) i_credit: assert ({cr_lotto, cr_a} == dut.d_capo[dut.cl]);
    i_owe: assert (owe == 4'(dut.deve[wl]) + 4'(cr_v && dut.cl == wl));
    // the copy which is followed
    i_whole: assert (i_mine == i_f && 4'(whole) == 4'(dut.quanti[wl]) + 4'(i_mine));
    if (w == IN) i_in: assert (bef == whole && nx[wl] != 0 && ac[wl] == tc_ && ak[wl] == tk);
    if (w == HERE) begin
      i_here: assert (bef < whole);
      if (bef == dut.quanti[wl]) i_new: assert (i_mine && dut.i_corsa == tc_ && dut.i_k == tk);
      else i_kept: assert (dut.cosa[{wl, turn_(dut.r_copia[wl], bef)}] == {tc_, tk});
    end
    if (w == GOING) begin
      i_at: assert (at <= passi[wl] + 16'd8 && (at < n_w) == (going && g_i == at && g_l == wl) && (at >= n_w || dut.c_copia == (tk[0] ^ (tipo[wl] == T_STATO))));
      for (int d = 1; d <= PO; d++) if (at >= 16'(d) && at - 16'(d) < n_w) assert (v_t[d] && v_l[d] == wl && v_s[d] == at - 16'(d) && e_c[d] == (tk[0] ^ (tipo[wl] == T_STATO)));
    end
  end
  // ---------------------------------------------------------------- the word which is followed (row trow[ws], word pw_) and the first word of the copy: where they are
  logic [1:0] gc; always_ff @(posedge clk) if (now && dut.entra) gc <= dut.r_copia[wl];                                    // the place of the copy which goes to the cassettes
  function automatic logic [HB-1:0] place_(input logic [LB-1:0] l, input logic [1:0] c); place_ = HB'(32'(base[l]) + 32'(rows[l]) * 32'(c)); endfunction
  wire [4:0] pw_ = wl_lane[27:23]; wire w_core = wl_lane[1];
  wire [1:0] cs = w == GOING ? gc : turn_(dut.r_copia[wl], bef); wire [HB-1:0] pl_ = place_(wl, cs);
  logic [31:0][15:0] mr, m0; for (genvar i = 0; i < 32; i++) begin : look assign mr[i] = dut.g_mem[i].m[HB'(pl_ + HB'(trow[ws]))]; assign m0[i] = dut.g_mem[i].m[pl_]; end
  wire i_ours = dut.i_v && dut.i_l == wl && (w == IN ? !dut.i_ultima : w == HERE && bef == dut.quanti[wl]);                // the line in the first register is of this copy
  wire row_in = 10'(trow[ws]) < rows[wl] && (w == HERE || (w == IN && 10'(nx[wl]) > trow[ws]));
  wire [15:0] step_at = 16'(ws) - primo[wl]; wire w_step = w == GOING && has && tipo[wl] != T_FERMATA;
  always_comb if (started) begin
    if (dut.i_v) i_line: assert (used[dut.i_l] && 10'(dut.i_riga) < rows[dut.i_l] && dut.i_ultima == (10'(dut.i_riga) + 10'd1 == rows[dut.i_l]) && nx[dut.i_l] == (dut.i_ultima ? 8'd0 : dut.i_riga + 8'd1));
    for (int l = 0; l < NLOT; l++) if (used[l]) assert (dut.w_base[l] == place_(LB'(l), dut.w_copia[l]) && dut.r_base[l] == place_(LB'(l), dut.r_copia[l]));
    if (row_in) begin
      if (i_ours && 10'(dut.i_riga) == trow[ws]) i_w1: assert (dut.i_d[pw_*16 +: 16] == tv); else i_w2: assert (mr[pw_] == tv);
    end
    if (w == IN || w == HERE) begin
      if (i_ours && dut.i_riga == 0) i_z1: assert (dut.i_d[15:0] == tw0); else i_z2: assert (m0[0] == tw0);
    end
    if (w == GOING) begin
      i_gc: assert (3'(gc) < q_max && (at >= n_w || dut.c_base == pl_) && (at == 0 || at > n_w || dut.e1_base == pl_) && (at > n_w || dut.r_copia[wl] == turn_(gc, 3'd1)));
      if (w_step && at <= step_at + 16'd1) i_w3: assert (mr[pw_] == tv);
      if (w_step && at == step_at + 16'd2) i_w4: assert (dut.riga_q[pw_*16 +: 16] == tv);
      if (w_step && wl_lane[0] && at == step_at + 16'd3) i_w5: assert (dut.e3_d[wi] == tv);
      for (int d = 1; d <= DT; d++) if (w_step && wl_lane[0] && at == step_at + 16'd3 + 16'(d)) assert (dut.cv[d][w_core] && dut.ca[d][w_core] == {wl_lane[22:12], tk[0] ^ (tipo[wl] == T_STATO)} && dut.cd[d][w_core] == tv);
      if (tipo[wl] == T_FERMATA) begin
        if (at <= 16'd1) i_z3: assert (m0[0] == tw0);
        if (at == 16'd2) i_z4: assert (dut.riga_q[15:0] == tw0);
        if (at == 16'd3) i_z5: assert (dut.e3_d[0] == tw0);
        for (int d = 1; d <= DT; d++) if (at == 16'd3 + 16'(d)) assert (dut.cf[d] == tw0);
      end
    end
    for (int i = 0; i < CN; i++) begin
      if (dut.e2_cv[i]) assert (dut.e2_posto[i] == lane[RB'(primo[v_l[2]] + v_s[2])][i][22:12] && dut.e2_par[i] == lane[RB'(primo[v_l[2]] + v_s[2])][i][27:23]);
      if (dut.e3_cv[i]) assert (dut.e3_posto[i] == lane[RB'(primo[v_l[3]] + v_s[3])][i][22:12]);
    end
  end
  // ---------------------------------------------------------------- it does not block: how many cycles are left, at most, before the copy leaves (r_w) and before a credit goes out (r_c)
  logic [6:0] r_w, r_c;
  always_comb begin
    unique case (fase)
      SCEGLIE: r_w = sl == wl ? 7'd8 + 7'(NCON) : 7'd4;
      LEGGE: r_w = sl == wl ? 7'd3 : 7'd7 + 7'(NCON);
      GUARDA: r_w = sl == wl ? 7'd2 : 7'd6 + 7'(NCON);
      DECIDE: r_w = sl == wl ? 7'd1 : 7'd5 + 7'(NCON);
      default: r_w = 7'(dut.restano) + (sl == wl ? 7'd8 + 7'(NCON) : 7'd4);
    endcase
    if (dut.quanti[wl] == 0) r_w = 7'd8 + 7'(2*NCON);        // its last line has just come: the module sees it from the next cycle
    r_c = dut.cl == wl ? (cr_v ? 7'd1 : 7'd3) : 7'd2;
  end
  always_comb if (started) begin
    if (choosing) i_free: assert (!dut.chiuso[sl]);
    if (dut.chiuso[wl]) i_waits: assert (dut.quanti[wl] != 0 && (stato != st_q || w != HERE || bef != 0 || newer || (!dead && !open_)));
    if (may) i_leave: assert (t_w + r_w <= 7'd8 + 7'(2*NCON)); else i_leave0: assert (t_w == 0 || stato != st_q || w == HERE);
    i_give: assert (owe == 0 ? t_c == 0 : t_c + r_c <= 7'd3);
  end
`endif
endmodule
