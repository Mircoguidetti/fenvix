// Macchina di una FPGA per l'ISA v4, V = 1: NX × NY core su un toro, il passo, la raccolta e la consegna dei lotti, la
// porta dell'host. docs/rtl-fpga/isa-v4/ISA-v4.md, docs/rtl-fpga/core-v4/PROGETTO-core-v4.md.
//
// Porta dell'host: come nella v2 (richiesta al ciclo q, risposta al ciclo q+1; con HR = 1 al ciclo q+6).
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
//       21 of the lane: LF [7:0], SC [15:8], LPC [31:16]; 0: there is no lane
//     1 agenda [n]; 2 raccolta [passo, pezzo da 64 bit]; 3 consegna [passo, pezzo]; 4 arrivi [lotto, parte];
//     5 partenze [lotto, parte]: solo scrittura, tranne 5 che in lettura dà le copie in viaggio del lotto (il credito).
// A motore non fermo una scrittura non fa niente e accende il bit 0 degli errori, come una lettura di un core.
// Errori: 0 comando a motore non fermo, 1 scontro su un collegamento x, 2 su un collegamento y, 3 due arrivi nello stesso
// core, 4 coda del programma vuota, 5 coda degli XSEND piena, 6 raccolta di un valore che non c'è, 7 lotto oltre Q.
//
// Nessun registro della macchina arriva dentro tutti i core, e nessuno dipende da tutti: i core sono sparsi su tutto il chip, e un filo così
// decide il clock (core di oggi: 112,9 MHz, dal ponte dell'host ai core). Ogni core ha una sua copia di quello che riceve (resta il
// salto da un registro alle copie, con poca logica); quello che torna passa da un registro per core e uno per riga. Lo controlla core-v4-shell/stima_yosys.py (`larghi`). `keep` è per la sintesi, che se no unisce
// i registri uguali; dopo, chi piazza può ancora copiarli.
module fnx4_macchina #(
  parameter int NX = 3, parameter int NY = 3,
  parameter int L = 14,
  parameter int W = 16384,
  parameter logic [2047:0] SENZA_MEM = '0,  // bit n = 1: il core n non ha la memoria locale
  parameter int DP = 2,                     // registri fra la decisione di avanzare e i core
  parameter int DT = 1,                     // registri fra la raccolta e le code dei core, in ognuno dei due versi, e fra la consegna e le cassette
  parameter int HR = 0,                     // 1: registri sulla porta dell'host, due all'andata e tre al ritorno
  parameter int CP = 256, parameter int XF = 512, parameter int CN = 8,
  parameter int NLOT = 64, parameter int NAG = 256, parameter int NRAC = 4096, parameter int NCON = 4096,
  parameter int NRIGHE = 1024, parameter int P = 4096,
  parameter int LANE = 0,                   // 1: the machine has a lane, core number NX x NY (docs/rtl-fpga/corsia-v4/CORSIA-v4.md, lane-circuit/PIANO.md)
  parameter int LF = 4, parameter int SC = 4, parameter int LPC = 4096,      // of the lane: latency, crossing, words of program of a slot
  parameter CAS_STYLE = "block"             // where the mailboxes are: "block" or "distributed" (LUTs), see fnx4_core.sv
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
  localparam int NQ = N + (LANE != 0 ? 1 : 0);              // queues of XSENDs: the lane is one more core for the collection
  // the shortest pause: the longest way of the torus and, with a lane, what CORSIA-v4.md §6 asks for
  function automatic int longest(input int a, input int b);
    longest = a > b ? a : b;
  endfunction
  localparam int HMAX = NX + NY - 2;
  localparam int HPAUSE = LANE == 0 ? HMAX : longest(longest(1, HMAX), longest(L + HMAX - LF - SC, LF + SC - L));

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
  logic        attivo, prep_inizio, atterra, atterra_fine, j_ap_su;
  logic        attivo_d, prep_inizio_d, prep_fine_d, av_d, fine_d;     // per la copia di ogni core

  // la richiesta come la vedono registri e tabelle; `e_avvio`: è una scrittura dell'avvio
  logic        m_req, m_we, e_avvio;
  logic [31:0] m_addr;
  logic [63:0] m_wd;
  // con HR = 1, prima, un registro vicino a chi chiede: sceglie il core, così il filo lungo fino ai core non porta logica
  // During the reset every core gets a read, that nobody listens to: it clears the bits 71:64 of a word of program whose other half never came (`high` in fnx4_core.sv)
  logic         d_req, d_we, d_avvio;
  logic [N-1:0] d_core;
  logic [31:0]  d_addr;
  logic [63:0]  d_wd;
  wire          va_avvio = h_req && h_we && h_addr[31:28] == 4'h8 && h_addr[4:0] == 5'd1;
  logic [N-1:0] va_core;
  always_comb for (int n = 0; n < N; n++) va_core[n] = h_req && !h_addr[31] && h_addr[30:20] == 11'(n);
  if (HR != 0) begin : g_porta
    always_ff @(posedge clk) begin
      d_req <= h_req && !rst; d_avvio <= va_avvio && !rst; d_core <= rst ? '1 : va_core;
      d_we <= h_we && !rst; d_addr <= h_addr; d_wd <= h_wd;
    end
    (* keep = "true" *) logic r_req, r_we, r_avvio;
    (* keep = "true" *) logic [31:0] r_addr;
    (* keep = "true" *) logic [63:0] r_wd;
    always_ff @(posedge clk) begin
      r_req <= d_req && !rst; r_avvio <= d_avvio && !rst;
      r_we <= d_we; r_addr <= d_addr; r_wd <= d_wd;
    end
    assign {m_req, m_we, e_avvio, m_addr, m_wd} = {r_req, r_we, r_avvio, r_addr, r_wd};
  end else begin : g_porta
    assign {d_req, d_we, d_avvio, d_core, d_addr, d_wd} = {h_req, h_we && !rst, va_avvio, va_core | {N{rst}}, h_addr, h_wd};
    assign {m_req, m_we, e_avvio, m_addr, m_wd} = {d_req, d_we, d_avvio, d_addr, d_wd};
  end
  wire        macch = m_addr[31];
  wire [2:0]  hz = m_addr[30:28];
  wire        scrive = m_req && macch && m_we && !attivo;
  wire        s_reg = scrive && hz == 3'd0;
  wire        avvio = e_avvio && !attivo;
  wire        cmd_vietato = m_req && attivo && (!macch || m_we);
  // un ciclo dopo il passo si ferma anche il resto: fino ad allora per l'host è ancora in scolo
  assign o_stato = (stato == 2'd0 && attivo) ? 2'd3 : stato;

  logic [5:0]   e_core [N], e_riga [NY], e_tutti;    // {secca, piena, vuota, arrivo, y, x}: errori di un core, di una riga di core
  logic [5:0]   e_lane;                              // the same, of the lane and of the crossing towards it
  logic         e_arrivo;
  logic [1:0]   r_rst;                               // il reset non va nei registri degli errori dei core: si buttano i primi due valori
  always_ff @(posedge clk) begin
    r_rst <= {r_rst[0], rst};
    if (rst) begin
      vcpl <= '0; maschera <= '0; corsa <= '0; n_vcycle <= '0; fermi <= 1'b0; ha_fermata <= 1'b0; n_agenda <= '0;
      n_passi <= '0; n_stato <= '0; rnd <= '0; q_max <= 3'd1; err <= '0;
    end else begin
      if (s_reg) unique case (m_addr[4:0])
        5'd0: vcpl <= m_wd[15:0];
        5'd1, 5'd9: corsa <= m_wd[15:0];
        5'd7: n_vcycle <= m_wd[31:0];
        5'd8: maschera <= m_wd[15:0];
        5'd10: fermi <= m_wd[0];
        5'd12: ha_fermata <= m_wd[0];
        5'd13: n_agenda <= m_wd[$clog2(NAG):0];
        5'd14: n_passi <= m_wd[$clog2(NRAC):0];
        5'd15: n_stato <= m_wd[LB:0];
        5'd16: rnd <= m_wd[8:0];
        5'd17: q_max <= m_wd[2:0];
        default: ;
      endcase
      err <= (err & ~((s_reg && m_addr[4:0] == 5'd3) ? m_wd[7:0] : 8'b0))
             | {e_arrivo, r_rst == 0 ? e_tutti : 6'b0, cmd_vietato};
    end
  end
  always_comb begin
    e_tutti = '0;
    for (int y = 0; y < NY; y++) e_tutti |= e_riga[y];
    if (LANE != 0) e_tutti |= e_lane;
  end
  always_ff @(posedge clk)
    for (int y = 0; y < NY; y++) begin
      e_riga[y] <= '0;
      for (int x = 0; x < NX; x++) for (int b = 0; b < 6; b++) if (e_core[y * NX + x][b]) e_riga[y][b] <= 1'b1;
    end

  // ---------------------------------------------------------------- passo, raccolta, consegna
  logic        pronto_v, pronto_stato, partito_v, ferm_v, ferm_k0, racc_vuota, cons_ferma;
  logic [LB-1:0] pronto_l, partito_l;
  logic [15:0] ferm_w;
  logic [2:0]  v_n;
  logic [15:0] x_testa [NQ];
  logic [NQ-1:0] x_togli;
  logic [N-1:0] cw_v;
  logic [11:0] cw_a [N];
  logic [15:0] cw_d [N];

  fnx4_passo #(.L(L), .DP(DP), .HMAX(HPAUSE), .NLOT(NLOT), .NAG(NAG)) u_passo (
    .clk(clk), .rst(rst), .avvio(avvio), .vcpl(vcpl), .n_vcycle(n_vcycle), .maschera(maschera), .fermi(fermi),
    .ha_fermata(ha_fermata), .q_max(q_max), .n_agenda(n_agenda), .n_stato(n_stato),
    .j_we(s_reg && m_addr[4:0] == 5'd6), .j_wd(m_wd[31:0]),
    .ag_we(scrive && hz == 3'd1), .ag_wa(m_addr[$clog2(NAG)-1:0]), .ag_wd(m_wd[23:0]),
    .pronto_v(pronto_v), .pronto_l(pronto_l), .pronto_stato(pronto_stato), .partito_v(partito_v), .partito_l(partito_l),
    .cred_v(cred_v), .cred_l(cred_lotto[LB-1:0]), .ferm_v(ferm_v), .ferm_k0(ferm_k0), .ferm_w(ferm_w),
    .racc_vuota(racc_vuota), .cons_ferma(cons_ferma), .stato(stato), .attivo(attivo), .prep_inizio(prep_inizio),
    .attivo_d(attivo_d), .prep_inizio_d(prep_inizio_d), .prep_fine_d(prep_fine_d), .av_d(av_d), .fine_d(fine_d),
    .atterra(atterra), .atterra_fine(atterra_fine), .j(j), .j_ap(j_ap), .j_ap_su(j_ap_su), .fatti(fatti), .t(t), .parola(parola), .v_l(m_addr[LB:1]), .v_n(v_n));

  fnx4_raccolta #(.N(NQ), .CN(CN), .DT(DT), .NLOT(NLOT), .NRAC(NRAC), .NRIGHE(NRIGHE)) u_raccolta (
    .clk(clk), .rst(rst), .prep_inizio(prep_inizio), .j(j), .corsa(corsa), .atterra(atterra), .atterra_fine(atterra_fine),
    .n_passi(n_passi), .q_max(q_max), .x_testa(x_testa), .x_togli(x_togli), .partito_v(partito_v), .partito_l(partito_l),
    .vuota(racc_vuota), .tr_we(scrive && hz == 3'd2), .tr_wa(m_addr[$clog2(NRAC)+1:0]), .tr_wd(m_wd),
    .dp_we(scrive && hz == 3'd5), .dp_wa(m_addr[LB:0]), .dp_wd(m_wd),
    .tx_v(tx_v), .tx_pronto(tx_pronto), .tx_a(tx_a), .tx_lotto(tx_lotto), .tx_corsa(tx_corsa), .tx_k(tx_k),
    .tx_riga(tx_riga), .tx_ultima(tx_ultima), .tx_d(tx_d));

  fnx4_consegna #(.N(N), .CN(CN), .DT(DT), .NLOT(NLOT), .NCON(NCON), .NRIGHE(NRIGHE)) u_consegna (
    .clk(clk), .rst(rst), .stato(stato), .corsa(corsa), .j_ap(j_ap), .j_ap_su(j_ap_su), .q_max(q_max),
    .rx_v(rx_v), .rx_lotto(rx_lotto), .rx_corsa(rx_corsa), .rx_k(rx_k), .rx_riga(rx_riga), .rx_ultima(rx_ultima), .rx_d(rx_d),
    .tc_we(scrive && hz == 3'd3), .tc_wa(m_addr[$clog2(NCON)+1:0]), .tc_wd(m_wd),
    .da_we(scrive && hz == 3'd4), .da_wa(m_addr[LB:0]), .da_wd(m_wd),
    .cw_v(cw_v), .cw_a(cw_a), .cw_d(cw_d), .pronto_v(pronto_v), .pronto_l(pronto_l), .pronto_stato(pronto_stato),
    .ferm_v(ferm_v), .ferm_k0(ferm_k0), .ferm_w(ferm_w), .ferma(cons_ferma), .e_arrivo(e_arrivo),
    .cr_v(cr_v), .cr_pronto(cr_pronto), .cr_a(cr_a), .cr_lotto(cr_lotto));

  assign o_j = j;
  assign o_errore = err != 0;

  // ---------------------------------------------------------------- core e nodi
  logic [N-1:0]  inj_v, arr_v, ox_v, oy_v;
  logic [10:0]   inj_dst [N], ox_dst [N], oy_dst [N];
  logic [7:0]    inj_rd [N], arr_rd [N], ox_rd [N], oy_rd [N];
  logic [15:0]   inj_val [N], arr_val [N], ox_val [N], oy_val [N];
  logic [63:0]   c_rd [N];                    // con HR = 1 è un registro, a zero se non si legge quel core
  logic [N-1:0]  c_av, c_fine;
  // messages between the cores and the lane
  logic [N-1:0]  tol_v, lane_v, lane_two;
  logic [2:0]    tol_port [N];
  logic [7:0]    lane_rd [N];
  logic [15:0]   lane_val [N];
  logic [63:0]   lane_h_rd;                   // answer of the lane, 0 when it was not asked, in the same cycle as those of the rows
  assign o_av = c_av[0];
  assign o_fine = c_fine[0];
  generate
    for (genvar n = 0; n < N; n++) begin : g_core
      localparam int X = n % NX, Y = n / NX;
      localparam int NXM = ((X + NX - 1) % NX) + Y * NX;      // nodo x-1
      localparam int NYM = X + ((Y + NY - 1) % NY) * NX;      // nodo y-1
      // la copia di questo core. `rnd` cambia solo a motore fermo; del bit basso di j il core guarda solo il
      // valore alla partenza
      (* keep = "true" *) logic       k_attivo, k_prep_inizio, k_prep_fine, k_av, k_fine, k_j0;
      (* keep = "true" *) logic [8:0] k_rnd;
      logic e_x, e_y, e_arr, e_vuota, e_piena, e_secca;
      always_ff @(posedge clk) begin
        k_attivo <= attivo_d; k_prep_inizio <= prep_inizio_d; k_prep_fine <= prep_fine_d; k_av <= av_d; k_fine <= fine_d;
        k_j0 <= j[0]; k_rnd <= rnd;
        e_core[n] <= {e_secca, e_piena, e_vuota, e_arr, e_y, e_x};
        if (LANE != 0 && k_attivo && (lane_two[n] || (lane_v[n] && arr_v[n]))) e_core[n][2] <= 1'b1;
      end
      assign c_av[n] = k_av;
      assign c_fine[n] = k_fine;
      // e la sua richiesta dell'host
      logic        k_req, k_we;
      logic [19:0] k_addr;
      logic [63:0] k_wd, k_rd;
      if (HR != 0) begin : g_porta
        (* keep = "true" *) logic r_req, r_we, r_letto;
        (* keep = "true" *) logic [19:0] r_addr;
        (* keep = "true" *) logic [63:0] r_wd;
        logic [63:0] r_rd;
        always_ff @(posedge clk) begin
          r_req <= d_core[n]; r_we <= d_we; r_addr <= d_addr[19:0]; r_wd <= d_wd;
          r_letto <= r_req;
          r_rd <= r_letto ? k_rd : '0;
        end
        assign {k_req, k_we, k_addr, k_wd} = {r_req, r_we, r_addr, r_wd};
        assign c_rd[n] = r_rd;
      end else begin : g_porta
        assign {k_req, k_we, k_addr, k_wd} = {d_core[n], d_we, d_addr[19:0], d_wd};
        assign c_rd[n] = k_rd;
      end
      // one write port for what arrives: the torus or the lane, never both in the same cycle
      wire         w_v = LANE != 0 ? (arr_v[n] || lane_v[n]) : arr_v[n];
      wire  [7:0]  w_rd = (LANE != 0 && lane_v[n]) ? lane_rd[n] : arr_rd[n];
      wire  [15:0] w_val = (LANE != 0 && lane_v[n]) ? lane_val[n] : arr_val[n];
      fnx4_core #(.L(L), .W(W), .MEM(!SENZA_MEM[n]), .P(P), .CP(CP), .XF(XF), .CAS_STYLE(CAS_STYLE), .LANE(LANE != 0 ? N : 0)) u_core (
        .clk(clk), .prep_inizio(k_prep_inizio), .prep_fine(k_prep_fine), .attivo(k_attivo), .av(k_av), .fine(k_fine), .j0(k_j0),
        .rnd(k_rnd), .h_v(k_req && !k_attivo), .h_we(k_we), .h_sp(k_addr[19:18]), .h_off(k_addr[17:0]), .h_wd(k_wd),
        .h_rd(k_rd),
        .inj_v(inj_v[n]), .inj_dst(inj_dst[n]), .inj_rd(inj_rd[n]), .inj_val(inj_val[n]),
        .lane_v(tol_v[n]), .lane_port(tol_port[n]),
        .arr_v(w_v), .arr_rd(w_rd), .arr_val(w_val),
        .x_testa(x_testa[n]), .x_togli(x_togli[n]), .cw_v(cw_v[n]), .cw_a(cw_a[n]), .cw_d(cw_d[n]),
        .t_wep(t_wep[n]), .t_wen(t_wen[n]), .t_mwe(t_mwe[n]), .t_xwe(t_xwe[n]),
        .t_wap(t_wap[n*11 +: 11]), .t_wan(t_wan[n*8 +: 8]), .t_wdp(t_wdp[n*17 +: 17]), .t_wdn(t_wdn[n*17 +: 17]),
        .t_mwa(t_mwa[n*15 +: 15]), .t_mwd(t_mwd[n*16 +: 16]), .t_xval(t_xval[n*16 +: 16]),
        .e_vuota(e_vuota), .e_piena(e_piena), .e_secca(e_secca));
      fnx_nodo #(.NX(NX), .X(X), .Y(Y)) u_nodo (
        .clk(clk), .attivo(k_attivo),
        .l_v(inj_v[n]), .l_dst(inj_dst[n]), .l_rd(inj_rd[n]), .l_val(inj_val[n]),
        .ix_v(ox_v[NXM]), .ix_dst(ox_dst[NXM]), .ix_rd(ox_rd[NXM]), .ix_val(ox_val[NXM]),
        .iy_v(oy_v[NYM]), .iy_dst(oy_dst[NYM]), .iy_rd(oy_rd[NYM]), .iy_val(oy_val[NYM]),
        .ox_v(ox_v[n]), .ox_dst(ox_dst[n]), .ox_rd(ox_rd[n]), .ox_val(ox_val[n]),
        .oy_v(oy_v[n]), .oy_dst(oy_dst[n]), .oy_rd(oy_rd[n]), .oy_val(oy_val[n]),
        .a_v(arr_v[n]), .a_rd(arr_rd[n]), .a_val(arr_val[n]),
        .e_x(e_x), .e_y(e_y), .e_arr(e_arr));
    end
  endgenerate

  // ---------------------------------------------------------------- lane
  generate
    if (LANE != 0) begin : g_lane
      // its copies of the signals, like those of a core
      (* keep = "true" *) logic l_attivo, l_prep_inizio, l_prep_fine, l_av, l_fine;
      (* keep = "true" *) logic d_lane, r_req, r_we;
      (* keep = "true" *) logic [19:0] r_addr;
      (* keep = "true" *) logic [63:0] r_wd;
      always_ff @(posedge clk) begin
        l_attivo <= attivo_d; l_prep_inizio <= prep_inizio_d; l_prep_fine <= prep_fine_d; l_av <= av_d; l_fine <= fine_d;
        d_lane <= h_req && !rst && !h_addr[31] && h_addr[30:20] == 11'(N);
        r_req <= d_lane; r_we <= d_we; r_addr <= d_addr[19:0]; r_wd <= d_wd;
      end
      logic [7:0]  a_v, s_v;
      logic [7:0]  a_rd [8], s_x [8], s_y [8], s_rd [8];
      logic [15:0] a_val [8], s_val [8];
      logic        e_vuota, e_piena, e_secca, e_xsend, e_port;
      logic [5:0]  e_first;
      always_ff @(posedge clk) begin
        // only while the engine runs: after the reset the crossings, which have none, may still have something on the way
        e_first <= l_attivo ? {e_secca, e_piena, e_vuota, e_xsend || e_port, 2'b0} : '0;
        e_lane <= e_first;
      end
      fnx5_lane #(.NX(NX), .LF(LF), .PC(LPC), .XF(XF), .DP(DP)) u_lane (
        .clk(clk), .rst(rst), .prep_inizio(l_prep_inizio), .prep_fine(l_prep_fine), .attivo(l_attivo), .av(l_av), .fine(l_fine),
        .drain(stato == 2'd3 || stato == 2'd0),
        .h_v(r_req), .h_we(r_we), .h_sp(r_addr[19:18]), .h_off(r_addr[17:0]), .h_wd(r_wd), .h_rd(lane_h_rd),
        .a_v(a_v), .a_rd(a_rd), .a_val(a_val), .s_v(s_v), .s_x(s_x), .s_y(s_y), .s_rd(s_rd), .s_val(s_val),
        .x_testa(x_testa[N]), .x_togli(x_togli[N]), .e_vuota(e_vuota), .e_piena(e_piena), .e_secca(e_secca), .e_two(e_xsend));
      fnx5_to_lane #(.N(N), .SC(SC)) u_to_lane (
        .clk(clk), .c_v(tol_v), .c_port(tol_port), .c_rd(inj_rd), .c_val(inj_val), .a_v(a_v), .a_rd(a_rd), .a_val(a_val), .e_two(e_port));
      fnx5_from_lane #(.NX(NX), .NY(NY), .SC(SC)) u_from_lane (
        .clk(clk), .s_v(s_v), .s_x(s_x), .s_y(s_y), .s_rd(s_rd), .s_val(s_val),
        .o_v(lane_v), .o_rd(lane_rd), .o_val(lane_val), .e_two(lane_two));
      if (HR == 0 || SC < 4 || SC > 255 || LF < 4 || LF >= L || N > 2047) begin : g_sizes
        $fatal(1, "fnx4_macchina: with a lane HR = 1, SC from 4 to 255, LF from 4 to L - 1, at most 2,047 cores");
      end
    end else begin : g_lane
      assign lane_v = '0; assign lane_two = '0; assign lane_h_rd = '0; assign e_lane = '0;
      for (genvar n = 0; n < N; n++) begin : g_none
        assign lane_rd[n] = '0; assign lane_val[n] = '0;
      end
    end
  endgenerate

  // ---------------------------------------------------------------- risposta dell'host
  logic        q_macch;
  logic [63:0] q_reg;
  logic        q_ack;
  always_ff @(posedge clk) begin
    q_ack <= m_req && !rst;
    q_macch <= macch;
    q_reg <= '0;
    if (hz == 3'd5) q_reg <= 64'(v_n);
    else if (hz == 3'd0) unique case (m_addr[4:0])
      5'd0: q_reg <= 64'(vcpl);
      5'd2: q_reg <= 64'(o_stato);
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
      5'd21: q_reg <= LANE != 0 ? {32'b0, 16'(LPC), 8'(SC), 8'(LF)} : '0;
      default: ;
    endcase
  end
  if (HR != 0) begin : g_risposta             // dai core: un registro per core (sopra), uno per riga, uno in fondo
    logic [63:0] a_reg, b_reg, somma, b_riga [NY];
    logic        a_ack, b_ack;
    function automatic logic [63:0] riga_di(input int y);
      riga_di = '0;
      for (int x = 0; x < NX; x++) riga_di |= c_rd[y * NX + x];
    endfunction
    always_ff @(posedge clk) begin
      a_reg <= q_macch ? q_reg : '0; b_reg <= a_reg;
      {h_ack, b_ack, a_ack} <= rst ? '0 : {b_ack, a_ack, q_ack};
      for (int y = 0; y < NY; y++) b_riga[y] <= riga_di(y);
      h_rd <= somma;
    end
    always_comb begin
      somma = b_reg;
      for (int y = 0; y < NY; y++) somma |= b_riga[y];
      if (LANE != 0) somma |= lane_h_rd;
    end
  end else begin : g_risposta
    logic [10:0] q_core;
    always_ff @(posedge clk) q_core <= h_addr[30:20];
    assign h_ack = q_ack;
    always_comb begin
      h_rd = q_macch ? q_reg : 64'b0;
      for (int n = 0; n < N; n++) if (!q_macch && 32'(q_core) == n) h_rd = c_rd[n];
    end
  end

  // il numero di lotto ha 6 bit nelle tabelle, il core 11 bit nelle corsie, la copia 2 bit; una voce delle tabelle ha al più 4 parole da
  // 64 bit (CN <= 8); la coda degli XSEND gira a una potenza di 2
  if (NLOT > 64 || NRIGHE > 65535 || NX * NY > 2048 || CN < 1 || CN > 8 || XF < 2 || XF != 1 << $clog2(XF) || DT < 1 || DP < 1) begin : g_misure
    $fatal(1, "fnx4_macchina: misure impossibili. NLOT al più 64, NRIGHE 65.535, 2.048 core, CN da 1 a 8, XF potenza di 2 e almeno 2, DT e DP almeno 1");
  end
  // a style with another name is ignored by the tools, without a word: the mailbox would go anywhere
  /* verilator lint_off WIDTHEXPAND */
  if (CAS_STYLE != "block" && CAS_STYLE != "distributed") begin : g_cassetta
    $fatal(1, "fnx4_macchina: CAS_STYLE must be block or distributed");
  end
  /* verilator lint_on WIDTHEXPAND */
endmodule
