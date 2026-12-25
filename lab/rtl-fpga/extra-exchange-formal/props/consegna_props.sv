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
    if (stato == FERMO) a_quiet: assert (cw_v == 0 && !pronto_v && !ferm_v || !ferma);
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
  // it does not block: a copy which may leave, first of its lot, leaves within TW cycles; a credit owed goes out within TC cycles in which it can
  logic [6:0] t_w, t_c;
  wire may = w == HERE && bef == 0 && (dead ? !newer : dc == 0 && open_);
  always_ff @(posedge clk) begin t_w <= rst || !may || now || stato != st_q ? 7'd0 : t_w + 7'd1; t_c <= rst || owe == 0 || credit_of(wl) ? 7'd0 : t_c + 7'(cr_pronto || !cr_v); end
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
endmodule
