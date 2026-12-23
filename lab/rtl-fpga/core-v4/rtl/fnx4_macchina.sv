// Macchina di una FPGA per l'ISA v4, V = 1: NX × NY core su un toro, il passo, la raccolta e la consegna dei lotti, la
// porta dell'host. docs/rtl-fpga/isa-v4/ISA-v4.md, docs/rtl-fpga/core-v4/PROGETTO-core-v4.md.
//
// Porta dell'host: come nella v2 (richiesta al ciclo q, risposta al ciclo q+1).
//   h_addr[31] = 0: un core: [30:20] numero, [19:18] spazio, [17:0] posto (fnx4_core.sv). Solo a motore fermo.
//   h_addr[31] = 1: la macchina, [30:28] zona:
//     0 registri [4:0]:
//        0 VCPL                       1 avvio: scrivendo parte una corsa; il dato è il suo numero (16 bit)
//        2 stato (0 fermo, 1 preparazione, 2 corsa, 3 scolo)       3 errori (i bit scritti a 1 si spengono)
//        4 ciclo t                    5 Vcycle chiusi dal reset     6 j              7 N
//        8 maschera della fermata     9 numero di corsa (caricamento e ripristino, ISA §5.6)
//       10 ingressi fermi (1)        11 parola della fermata dell'ultimo Vcycle      12 il programma ha la fermata
//       13 voci dell'agenda          14 passi della raccolta       15 lotti di stato in arrivo
//       16 Rnd                       17 Q
//       misure del core costruito (sola lettura):    18 L [7:0], NX [15:8], NY [23:16], W [39:24], CP [55:40]
//       19 CN [7:0], NLOT [15:8], NAG [31:16], XF [47:32], NRIGHE [63:48]       20 NRAC [15:0], NCON [31:16], P [47:32], DT [55:48], DP [63:56]
//     1 agenda [n]; 2 raccolta [passo, pezzo da 64 bit]; 3 consegna [passo, pezzo]; 4 arrivi [lotto, parte];
//     5 partenze [lotto, parte]: solo scrittura, tranne 5 che in lettura dà le copie in viaggio del lotto (il credito).
// A motore non fermo una scrittura non fa niente e accende il bit 0 degli errori, come una lettura di un core.
// Errori: 0 comando a motore non fermo, 1 scontro su un collegamento x, 2 su un collegamento y, 3 due arrivi nello stesso
// core, 4 coda del programma vuota, 5 coda degli XSEND piena, 6 raccolta di un valore che non c'è, 7 lotto oltre Q.
module fnx4_macchina #(
  parameter int NX = 3, parameter int NY = 3,
  parameter int L = 14,
  parameter int W = 16384,
  parameter logic [2047:0] SENZA_MEM = '0,  // bit n = 1: il core n non ha la memoria locale
  parameter int DP = 2,                     // registri fra la decisione di avanzare e i core
  parameter int DT = 1,                     // registri fra la raccolta e le code dei core, in ognuno dei due versi, e fra la consegna e le cassette
  parameter int CP = 256, parameter int XF = 512, parameter int CN = 8,
  parameter int NLOT = 64, parameter int NAG = 256, parameter int NRAC = 4096, parameter int NCON = 4096,
  parameter int NRIGHE = 1024, parameter int P = 4096
) (
  input  logic        clk, rst,
  input  logic        h_req, h_we,
  input  logic [31:0] h_addr,
  input  logic [63:0] h_wd,
  output logic        h_ack,
  output logic [63:0] h_rd,
  // righe in uscita e in arrivo, crediti nei due versi
  output logic        tx_v, input logic tx_pronto,
  output logic [7:0]  tx_a, output logic [15:0] tx_lotto, tx_corsa, output logic [31:0] tx_k,
  output logic [7:0]  tx_riga, output logic tx_ultima, output logic [511:0] tx_d,
  input  logic        rx_v,
  input  logic [15:0] rx_lotto, rx_corsa, input logic [31:0] rx_k,
  input  logic [7:0]  rx_riga, input logic rx_ultima, input logic [511:0] rx_d,
  output logic        cr_v, input logic cr_pronto, output logic [7:0] cr_a, output logic [15:0] cr_lotto,
  input  logic        cred_v, input logic [15:0] cred_lotto,
  // stato del motore e segnali veri di scrittura di ogni core, per il banco di prova
  output logic [1:0]  o_stato,
  output logic        o_av, o_fine, o_errore,
  output logic [31:0] o_j,
  output logic [NX*NY-1:0]    t_wep, t_wen, t_mwe, t_xwe,
  output logic [NX*NY*11-1:0] t_wap,
  output logic [NX*NY*8-1:0]  t_wan,
  output logic [NX*NY*17-1:0] t_wdp, t_wdn,
  output logic [NX*NY*15-1:0] t_mwa,
  output logic [NX*NY*16-1:0] t_mwd, t_xval
);
  localparam int N = NX * NY;
  localparam int LB = $clog2(NLOT);

  // ---------------------------------------------------------------- registri e comandi dell'host
  logic [15:0] vcpl, maschera, corsa;
  logic [31:0] n_vcycle;
  logic        fermi, ha_fermata;
  logic [$clog2(NAG):0]  n_agenda;
  logic [$clog2(NRAC):0] n_passi;
  logic [LB:0] n_stato;
  logic [8:0]  rnd;
  logic [2:0]  q_max;
  logic [7:0]  err;

  logic [1:0]  stato;
  logic [31:0] j, j_ap, fatti;
  logic [15:0] t, parola;
  logic        attivo, prep_inizio, prep_fine, av, fine, atterra, atterra_fine, j_ap_su;

  wire        macch = h_addr[31];
  wire [10:0] hc = h_addr[30:20];
  wire [2:0]  hz = h_addr[30:28];
  wire        cmd_core = h_req && !macch && !attivo;
  wire        scrive = h_req && macch && h_we && !attivo;
  wire        s_reg = scrive && hz == 3'd0;
  wire        avvio = s_reg && h_addr[4:0] == 5'd1;
  wire        cmd_vietato = h_req && attivo && (!macch || h_we);

  logic [N-1:0] e_x, e_y, e_arr, e_vuota, e_piena, e_secca;
  logic         e_arrivo;
  always_ff @(posedge clk) begin
    if (rst) begin
      vcpl <= '0; maschera <= '0; corsa <= '0; n_vcycle <= '0; fermi <= 1'b0; ha_fermata <= 1'b0; n_agenda <= '0;
      n_passi <= '0; n_stato <= '0; rnd <= '0; q_max <= 3'd1; err <= '0;
    end else begin
      if (s_reg) unique case (h_addr[4:0])
        5'd0: vcpl <= h_wd[15:0];
        5'd1, 5'd9: corsa <= h_wd[15:0];
        5'd7: n_vcycle <= h_wd[31:0];
        5'd8: maschera <= h_wd[15:0];
        5'd10: fermi <= h_wd[0];
        5'd12: ha_fermata <= h_wd[0];
        5'd13: n_agenda <= h_wd[$clog2(NAG):0];
        5'd14: n_passi <= h_wd[$clog2(NRAC):0];
        5'd15: n_stato <= h_wd[LB:0];
        5'd16: rnd <= h_wd[8:0];
        5'd17: q_max <= h_wd[2:0];
        default: ;
      endcase
      err <= (err & ~((s_reg && h_addr[4:0] == 5'd3) ? h_wd[7:0] : 8'b0))
             | {e_arrivo, |e_secca, |e_piena, |e_vuota, |e_arr, |e_y, |e_x, cmd_vietato};
    end
  end

  // ---------------------------------------------------------------- passo, raccolta, consegna
  logic        pronto_v, pronto_stato, partito_v, ferm_v, ferm_k0, racc_vuota, cons_ferma;
  logic [LB-1:0] pronto_l, partito_l;
  logic [15:0] ferm_w;
  logic [2:0]  v_n;
  logic [15:0] x_testa [N];
  logic [N-1:0] x_togli, cw_v;
  logic [11:0] cw_a [N];
  logic [15:0] cw_d [N];

  fnx4_passo #(.L(L), .DP(DP), .HMAX(NX + NY - 2), .NLOT(NLOT), .NAG(NAG)) u_passo (
    .clk(clk), .rst(rst), .avvio(avvio), .vcpl(vcpl), .n_vcycle(n_vcycle), .maschera(maschera), .fermi(fermi),
    .ha_fermata(ha_fermata), .q_max(q_max), .n_agenda(n_agenda), .n_stato(n_stato),
    .j_we(s_reg && h_addr[4:0] == 5'd6), .j_wd(h_wd[31:0]),
    .ag_we(scrive && hz == 3'd1), .ag_wa(h_addr[$clog2(NAG)-1:0]), .ag_wd(h_wd[23:0]),
    .pronto_v(pronto_v), .pronto_l(pronto_l), .pronto_stato(pronto_stato), .partito_v(partito_v), .partito_l(partito_l),
    .cred_v(cred_v), .cred_l(cred_lotto[LB-1:0]), .ferm_v(ferm_v), .ferm_k0(ferm_k0), .ferm_w(ferm_w),
    .racc_vuota(racc_vuota), .cons_ferma(cons_ferma), .stato(stato), .attivo(attivo), .prep_inizio(prep_inizio),
    .prep_fine(prep_fine), .av(av), .fine(fine), .atterra(atterra), .atterra_fine(atterra_fine), .j(j), .j_ap(j_ap),
    .j_ap_su(j_ap_su), .fatti(fatti), .t(t), .parola(parola), .v_l(h_addr[LB:1]), .v_n(v_n));

  fnx4_raccolta #(.N(N), .CN(CN), .DT(DT), .NLOT(NLOT), .NRAC(NRAC), .NRIGHE(NRIGHE)) u_raccolta (
    .clk(clk), .rst(rst), .prep_inizio(prep_inizio), .j(j), .corsa(corsa), .atterra(atterra), .atterra_fine(atterra_fine),
    .n_passi(n_passi), .q_max(q_max), .x_testa(x_testa), .x_togli(x_togli), .partito_v(partito_v), .partito_l(partito_l),
    .vuota(racc_vuota), .tr_we(scrive && hz == 3'd2), .tr_wa(h_addr[$clog2(NRAC)+1:0]), .tr_wd(h_wd),
    .dp_we(scrive && hz == 3'd5), .dp_wa(h_addr[LB:0]), .dp_wd(h_wd),
    .tx_v(tx_v), .tx_pronto(tx_pronto), .tx_a(tx_a), .tx_lotto(tx_lotto), .tx_corsa(tx_corsa), .tx_k(tx_k),
    .tx_riga(tx_riga), .tx_ultima(tx_ultima), .tx_d(tx_d));

  fnx4_consegna #(.N(N), .CN(CN), .DT(DT), .NLOT(NLOT), .NCON(NCON), .NRIGHE(NRIGHE)) u_consegna (
    .clk(clk), .rst(rst), .stato(stato), .corsa(corsa), .j_ap(j_ap), .j_ap_su(j_ap_su), .q_max(q_max),
    .rx_v(rx_v), .rx_lotto(rx_lotto), .rx_corsa(rx_corsa), .rx_k(rx_k), .rx_riga(rx_riga), .rx_ultima(rx_ultima), .rx_d(rx_d),
    .tc_we(scrive && hz == 3'd3), .tc_wa(h_addr[$clog2(NCON)+1:0]), .tc_wd(h_wd),
    .da_we(scrive && hz == 3'd4), .da_wa(h_addr[LB:0]), .da_wd(h_wd),
    .cw_v(cw_v), .cw_a(cw_a), .cw_d(cw_d), .pronto_v(pronto_v), .pronto_l(pronto_l), .pronto_stato(pronto_stato),
    .ferm_v(ferm_v), .ferm_k0(ferm_k0), .ferm_w(ferm_w), .ferma(cons_ferma), .e_arrivo(e_arrivo),
    .cr_v(cr_v), .cr_pronto(cr_pronto), .cr_a(cr_a), .cr_lotto(cr_lotto));

  assign o_stato = stato;
  assign o_av = av;
  assign o_fine = fine;
  assign o_j = j;
  assign o_errore = err != 0;

  // ---------------------------------------------------------------- core e nodi
  logic [N-1:0]  inj_v, arr_v, ox_v, oy_v;
  logic [10:0]   inj_dst [N], ox_dst [N], oy_dst [N];
  logic [7:0]    inj_rd [N], arr_rd [N], ox_rd [N], oy_rd [N];
  logic [15:0]   inj_val [N], arr_val [N], ox_val [N], oy_val [N];
  logic [63:0]   c_rd [N];
  generate
    for (genvar n = 0; n < N; n++) begin : g_core
      localparam int X = n % NX, Y = n / NX;
      localparam int NXM = ((X + NX - 1) % NX) + Y * NX;      // nodo x-1
      localparam int NYM = X + ((Y + NY - 1) % NY) * NX;      // nodo y-1
      fnx4_core #(.L(L), .W(W), .MEM(!SENZA_MEM[n]), .P(P), .CP(CP), .XF(XF)) u_core (
        .clk(clk), .prep_inizio(prep_inizio), .prep_fine(prep_fine), .attivo(attivo), .av(av), .fine(fine), .j0(j[0]),
        .rnd(rnd), .h_v(cmd_core && hc == 11'(n)), .h_we(h_we), .h_sp(h_addr[19:18]), .h_off(h_addr[17:0]), .h_wd(h_wd),
        .h_rd(c_rd[n]),
        .inj_v(inj_v[n]), .inj_dst(inj_dst[n]), .inj_rd(inj_rd[n]), .inj_val(inj_val[n]),
        .arr_v(arr_v[n]), .arr_rd(arr_rd[n]), .arr_val(arr_val[n]),
        .x_testa(x_testa[n]), .x_togli(x_togli[n]), .cw_v(cw_v[n]), .cw_a(cw_a[n]), .cw_d(cw_d[n]),
        .t_wep(t_wep[n]), .t_wen(t_wen[n]), .t_mwe(t_mwe[n]), .t_xwe(t_xwe[n]),
        .t_wap(t_wap[n*11 +: 11]), .t_wan(t_wan[n*8 +: 8]), .t_wdp(t_wdp[n*17 +: 17]), .t_wdn(t_wdn[n*17 +: 17]),
        .t_mwa(t_mwa[n*15 +: 15]), .t_mwd(t_mwd[n*16 +: 16]), .t_xval(t_xval[n*16 +: 16]),
        .e_vuota(e_vuota[n]), .e_piena(e_piena[n]), .e_secca(e_secca[n]));
      fnx_nodo #(.NX(NX), .X(X), .Y(Y)) u_nodo (
        .clk(clk), .attivo(attivo),
        .l_v(inj_v[n]), .l_dst(inj_dst[n]), .l_rd(inj_rd[n]), .l_val(inj_val[n]),
        .ix_v(ox_v[NXM]), .ix_dst(ox_dst[NXM]), .ix_rd(ox_rd[NXM]), .ix_val(ox_val[NXM]),
        .iy_v(oy_v[NYM]), .iy_dst(oy_dst[NYM]), .iy_rd(oy_rd[NYM]), .iy_val(oy_val[NYM]),
        .ox_v(ox_v[n]), .ox_dst(ox_dst[n]), .ox_rd(ox_rd[n]), .ox_val(ox_val[n]),
        .oy_v(oy_v[n]), .oy_dst(oy_dst[n]), .oy_rd(oy_rd[n]), .oy_val(oy_val[n]),
        .a_v(arr_v[n]), .a_rd(arr_rd[n]), .a_val(arr_val[n]),
        .e_x(e_x[n]), .e_y(e_y[n]), .e_arr(e_arr[n]));
    end
  endgenerate

  // ---------------------------------------------------------------- risposta dell'host (ciclo dopo la richiesta)
  logic        q_macch;
  logic [10:0] q_core;
  logic [63:0] q_reg;
  always_ff @(posedge clk) begin
    h_ack <= h_req && !rst;
    q_macch <= macch;
    q_core <= hc;
    q_reg <= '0;
    if (hz == 3'd5) q_reg <= 64'(v_n);
    else if (hz == 3'd0) unique case (h_addr[4:0])
      5'd0: q_reg <= 64'(vcpl);
      5'd2: q_reg <= 64'(stato);
      5'd3: q_reg <= 64'(err);
      5'd4: q_reg <= 64'(t);
      5'd5: q_reg <= 64'(fatti);
      5'd6: q_reg <= 64'(j);
      5'd7: q_reg <= 64'(n_vcycle);
      5'd8: q_reg <= 64'(maschera);
      5'd9: q_reg <= 64'(corsa);
      5'd10: q_reg <= 64'(fermi);
      5'd11: q_reg <= 64'(parola);
      5'd12: q_reg <= 64'(ha_fermata);
      5'd13: q_reg <= 64'(n_agenda);
      5'd14: q_reg <= 64'(n_passi);
      5'd15: q_reg <= 64'(n_stato);
      5'd16: q_reg <= 64'(rnd);
      5'd17: q_reg <= 64'(q_max);
      5'd18: q_reg <= {8'b0, 16'(CP), 16'(W), 8'(NY), 8'(NX), 8'(L)};
      5'd19: q_reg <= {16'(NRIGHE), 16'(XF), 16'(NAG), 8'(NLOT), 8'(CN)};
      5'd20: q_reg <= {8'(DP), 8'(DT), 16'(P), 16'(NCON), 16'(NRAC)};
      default: ;
    endcase
  end
  always_comb begin
    h_rd = q_macch ? q_reg : 64'b0;
    for (int n = 0; n < N; n++) if (!q_macch && 32'(q_core) == n) h_rd = c_rd[n];
  end

  // il numero di lotto ha 6 bit nelle tabelle, il core 11 bit nelle corsie, la copia 2 bit; una voce delle tabelle ha al più 4 parole da
  // 64 bit (CN <= 8); la coda degli XSEND gira a una potenza di 2
  if (NLOT > 64 || NRIGHE > 65535 || NX * NY > 2048 || CN < 1 || CN > 8 || XF < 2 || XF != 1 << $clog2(XF) || DT < 1 || DP < 1) begin : g_misure
    $fatal(1, "fnx4_macchina: misure impossibili. NLOT al più 64, NRIGHE 65.535, 2.048 core, CN da 1 a 8, XF potenza di 2 e almeno 2, DT e DP almeno 1");
  end
endmodule
