// The loading of the tables by the host, for the three modules of the core v4 (original files, small sizes). The other proofs start with the tables already written; here everything is free:
// what is written at one place (chosen by the solver) is what that place holds afterwards, for ever, and the counters written together with the shape of a lot start again.
// No assumption on the environment.
module load_raccolta #(parameter int N = 2, parameter int CN = 2, parameter int DT = 2, parameter int NLOT = 2, parameter int NRAC = 4, parameter int NRIGHE = 8) (
  input logic clk, rst, prep_inizio, atterra, atterra_fine, tx_pronto, tr_we, dp_we, input logic [31:0] j, input logic [15:0] corsa, vcpl, input logic [$clog2(NRAC):0] n_passi,
  input logic [2:0] q_max, input logic [N-1:0][15:0] testa, input logic [$clog2(NRAC)+1:0] tr_wa, input logic [$clog2(NLOT):0] dp_wa, input logic [63:0] tr_wd, dp_wd,
  input logic [$clog2(NRAC)-1:0] s, input logic i, input logic [$clog2(NLOT)-1:0] l
);
  localparam int LB = $clog2(NLOT), RB = $clog2(NRAC), HB = $clog2(NRIGHE);
  logic [15:0] x_testa [N]; always_comb for (int n = 0; n < N; n++) x_testa[n] = testa[n];
  logic [N-1:0] x_togli; logic partito_v, vuota, tx_v, tx_ultima; logic [LB-1:0] partito_l; logic [7:0] tx_a, tx_riga; logic [15:0] tx_lotto, tx_corsa; logic [31:0] tx_k; logic [511:0] tx_d;
  fnx4_raccolta #(.N(N), .CN(CN), .DT(DT), .NLOT(NLOT), .NRAC(NRAC), .NRIGHE(NRIGHE)) dut (.*);
  logic started = 1'b0, tv = 1'b0, fv = 1'b0, cv = 1'b0, now; logic [63:0] tm; logic [23:0] fm, cm; logic [RB-1:0] s_q; logic i_q; logic [LB-1:0] l_q;
  always_ff @(posedge clk) begin
    started <= 1'b1; s_q <= s; i_q <= i; l_q <= l; now <= dp_we && dp_wa == {l, 1'b0};
    if (tr_we && tr_wa == {s, 1'b0, i}) begin tv <= 1'b1; tm <= tr_wd; end
    if (dp_we && dp_wa == {l, 1'b0}) begin fv <= 1'b1; fm <= dp_wd[23:0]; end
    if (dp_we && dp_wa == {l, 1'b1}) begin cv <= 1'b1; cm <= dp_wd[23:0]; end
  end
  always_comb if (started) assume (s == s_q && i == i_q && l == l_q);          // the place looked at does not change
  always_comb begin
    if (tv) a_step: assert ((i ? dut.g_tr[1].tr[s] : dut.g_tr[0].tr[s]) == tm);
    if (fv) a_shape: assert (dut.d_forma[l] == fm);
    if (cv) a_head: assert (dut.d_capo[l] == cm);
    if (started && now) a_again: assert (dut.copia[l] == 0 && dut.inizio[l] == fm[HB-1:0]);
  end
endmodule

module load_consegna #(parameter int N = 2, parameter int CN = 2, parameter int DT = 2, parameter int NLOT = 2, parameter int NCON = 4, parameter int NRIGHE = 8) (
  input logic clk, rst, j_ap_su, rx_v, cr_pronto, tc_we, da_we, input logic [1:0] stato, input logic [15:0] corsa, input logic [31:0] j_ap, input logic [2:0] q_max,
  input logic [15:0] rx_lotto, rx_corsa, input logic [31:0] rx_k, input logic [7:0] rx_riga, input logic rx_ultima, input logic [511:0] rx_d,
  input logic [$clog2(NCON)+1:0] tc_wa, input logic [$clog2(NLOT):0] da_wa, input logic [63:0] tc_wd, da_wd,
  input logic [$clog2(NCON)-1:0] s, input logic i, input logic [$clog2(NLOT)-1:0] l
);
  localparam int LB = $clog2(NLOT), RB = $clog2(NCON), HB = $clog2(NRIGHE);
  logic [N-1:0] cw_v; logic [11:0] cw_a [N]; logic [15:0] cw_d [N]; logic pronto_v, pronto_stato, ferm_v, ferm_k0, ferma, e_arrivo, cr_v; logic [LB-1:0] pronto_l; logic [15:0] ferm_w, cr_lotto; logic [7:0] cr_a;
  fnx4_consegna #(.N(N), .CN(CN), .DT(DT), .NLOT(NLOT), .NCON(NCON), .NRIGHE(NRIGHE)) dut (.*);
  logic started = 1'b0, tv = 1'b0, fv = 1'b0, cv = 1'b0, now; logic [63:0] tm; logic [59:0] fm; logic [23:0] cm; logic [RB-1:0] s_q; logic i_q; logic [LB-1:0] l_q;
  always_ff @(posedge clk) begin
    started <= 1'b1; s_q <= s; i_q <= i; l_q <= l; now <= da_we && da_wa == {l, 1'b0};
    if (tc_we && tc_wa == {s, 1'b0, i}) begin tv <= 1'b1; tm <= tc_wd; end
    if (da_we && da_wa == {l, 1'b0}) begin fv <= 1'b1; fm <= da_wd[59:0]; end
    if (da_we && da_wa == {l, 1'b1}) begin cv <= 1'b1; cm <= da_wd[23:0]; end
  end
  always_comb if (started) assume (s == s_q && i == i_q && l == l_q);
  always_comb begin
    if (tv) a_step: assert ((i ? dut.g_tc[1].tc[s] : dut.g_tc[0].tc[s]) == tm);
    if (fv) a_shape: assert (dut.d_forma[l] == fm);
    if (cv) a_head: assert (dut.d_capo[l] == cm);
    if (started && now) a_again: assert (dut.w_copia[l] == 0 && dut.r_copia[l] == 0 && dut.w_base[l] == fm[2 +: HB] && dut.r_base[l] == fm[2 +: HB]);
  end
endmodule

module load_passo #(parameter int L = 3, parameter int DP = 3, parameter int HMAX = 2, parameter int NLOT = 2, parameter int NAG = 4) (
  input logic clk, rst, avvio, fermi, ha_fermata, j_we, pronto_v, pronto_stato, partito_v, cred_v, ferm_v, ferm_k0, racc_vuota, cons_ferma, ag_we,
  input logic [15:0] vcpl, maschera, ferm_w, input logic [31:0] n_vcycle, j_wd, input logic [2:0] q_max, input logic [$clog2(NAG):0] n_agenda, input logic [$clog2(NLOT):0] n_stato,
  input logic [$clog2(NLOT)-1:0] pronto_l, partito_l, cred_l, v_l, input logic [$clog2(NAG)-1:0] ag_wa, s, input logic [23:0] ag_wd
);
  logic [1:0] stato; logic attivo, prep_inizio, attivo_d, prep_inizio_d, prep_fine_d, av_d, fine_d, atterra, atterra_fine, j_ap_su; logic [31:0] j, j_ap, fatti; logic [15:0] t, parola; logic [2:0] v_n;
  fnx4_passo #(.L(L), .DP(DP), .HMAX(HMAX), .NLOT(NLOT), .NAG(NAG)) dut (.*);
  logic started = 1'b0, tv = 1'b0; logic [23:0] tm; logic [$clog2(NAG)-1:0] s_q;
  always_ff @(posedge clk) begin started <= 1'b1; s_q <= s; if (ag_we && ag_wa == s) begin tv <= 1'b1; tm <= ag_wd; end end
  always_comb if (started) assume (s == s_q);
  always_comb if (tv) a_entry: assert (dut.ag[s] == tm);
endmodule
