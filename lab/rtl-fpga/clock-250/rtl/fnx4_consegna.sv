// La consegna: righe in arrivo -> memoria di arrivo -> cassette (ISA-v4 §5.1, §5.2, §5.6; PROGETTO-core-v4.md §2.4).
//
// Ogni lotto in arrivo ha Q posti: chi manda ha un credito per ognuno, quindi la porta di arrivo non dice mai di aspettare,
// e i lotti non si fermano fra loro (una coda per lotto). Un lotto intero si guarda in quest'ordine:
//   1. corsa più nuova di quella della FPGA -> aspetta (anche a FPGA ferma: la corsa sta per partire);
//   2. corsa vecchia, o FPGA ferma (in scolo: qualunque lotto che non sia di stato) -> si butta;
//   3. copia ancora in uso (apertura, §5.2) -> aspetta;
//   4. se no si scrive nelle cassette, passo per passo, e alla fine è "pronto".
// La decisione prende due cicli: GUARDA fa i confronti, DECIDE li usa. Se fra i due cambia lo stato o j si guarda di nuovo;
// il numero di corsa cambia solo a FPGA ferma (lì un lotto si butta o aspetta) e l'avvio cambia anche lo stato.
// Fra la consegna e le cassette ci sono DT registri, come fra la raccolta e le code: la sintesi può spanderli su tutto il chip. Con DT >= 2 il
// primo è una copia di tutte le corsie per ogni gruppo di 16 core, e la scelta si fa dentro il gruppo: nessun registro arriva a più di 16 core.
// Chi aspetta si riguarda solo quando cambia qualcosa (j o stato; una corsa nuova cambia anche lo stato). Quando un lotto esce, torna un credito.
module fnx4_consegna #(
  parameter int N = 9, parameter int CN = 8, parameter int DT = 1, parameter int NLOT = 64, parameter int NCON = 4096, parameter int NRIGHE = 1024
) (
  input  logic        clk, rst,
  input  logic [1:0]  stato,
  input  logic [15:0] corsa,
  input  logic [31:0] j_ap, input logic j_ap_su,
  input  logic [2:0]  q_max,
  // righe in arrivo (sempre accettate)
  input  logic        rx_v,
  input  logic [15:0] rx_lotto, rx_corsa,
  input  logic [31:0] rx_k,
  input  logic [7:0]  rx_riga,
  input  logic        rx_ultima,
  input  logic [511:0] rx_d,
  // tabelle, scritte dall'host a motore fermo
  input  logic        tc_we, input logic [$clog2(NCON)+1:0] tc_wa, input logic [63:0] tc_wd,   // {passo, pezzo}
  input  logic        da_we, input logic [$clog2(NLOT):0] da_wa, input logic [63:0] da_wd,     // {lotto, parte}
  // cassette
  output logic [N-1:0] cw_v,
  output logic [11:0]  cw_a [N],
  output logic [15:0]  cw_d [N],
  // eventi
  output logic        pronto_v, output logic [$clog2(NLOT)-1:0] pronto_l, output logic pronto_stato,
  output logic        ferm_v, ferm_k0, output logic [15:0] ferm_w,
  output logic        ferma,                 // nessuna scrittura in corso
  output logic        e_arrivo,              // più copie di Q dello stesso lotto: il credito non è stato rispettato
  // crediti che tornano a chi manda
  output logic        cr_v, input logic cr_pronto,
  output logic [7:0]  cr_a,                  // FPGA che ha mandato il lotto, 255 l'host
  output logic [15:0] cr_lotto               // numero del lotto per chi l'ha mandato
);
  localparam int LB = $clog2(NLOT), RB = $clog2(NCON), HB = $clog2(NRIGHE);
  localparam logic [1:0] FERMO = 0, SCOLO = 3;
  localparam logic [1:0] T_STATO = 0, T_FERMATA = 2;
  localparam int BT = 10 + 28 * CN;
  localparam int NP = (BT + 63) / 64;

  // ---------------------------------------------------------------- arrivi: {passi, primo passo, righe, base, tipo} e {numero, da chi}
  logic [59:0] d_forma [0:NLOT-1];
  logic [23:0] d_capo [0:NLOT-1];
  always_ff @(posedge clk) begin
    if (da_we && !da_wa[0]) d_forma[da_wa[LB:1]] <= da_wd[59:0];
    if (da_we && da_wa[0]) d_capo[da_wa[LB:1]] <= da_wd[23:0];
  end

  // ---------------------------------------------------------------- porta di arrivo
  logic          i_v, i_ultima;
  logic [LB-1:0] i_l;
  logic [15:0]   i_corsa;
  logic [31:0]   i_k;
  logic [7:0]    i_riga;
  logic [511:0]  i_d;
  always_ff @(posedge clk) begin
    i_v <= rx_v && !rst; i_ultima <= rx_ultima; i_l <= rx_lotto[LB-1:0]; i_corsa <= rx_corsa; i_k <= rx_k;
    i_riga <= rx_riga; i_d <= rx_d;
  end
  logic [1:0]    w_copia [0:NLOT-1], r_copia [0:NLOT-1];     // posto che si riempie, posto più vecchio
  logic [HB-1:0] w_base [0:NLOT-1], r_base [0:NLOT-1];
  logic [47:0]   cosa [0:4*NLOT-1];                          // {corsa, k} di ogni posto
  wire i_fine = i_v && i_ultima;
  wire w_giro = {1'b0, w_copia[i_l]} + 3'd1 == q_max;
  logic          esce;                                       // il lotto `sl` lascia il suo posto
  logic [LB-1:0] sl;                                         // lotto scelto
  // la forma e il posto del lotto scelto, letti in LEGGE; il posto dopo, calcolato in GUARDA: `sl` non cambia da LEGGE a DECIDE
  logic [59:0]   sf;
  logic [1:0]    x_copia, n_copia;
  logic [HB-1:0] x_base, n_base;
  wire r_giro = {1'b0, x_copia} + 3'd1 == q_max;
  always_ff @(posedge clk) begin
    sf <= d_forma[sl]; x_copia <= r_copia[sl]; x_base <= r_base[sl];
    n_copia <= r_giro ? 2'd0 : x_copia + 2'd1;
    n_base <= r_giro ? sf[2 +: HB] : x_base + HB'(sf[27:18]);
  end
  always_ff @(posedge clk) begin
    if (i_fine) cosa[{i_l, w_copia[i_l]}] <= {i_corsa, i_k};
    if (da_we && !da_wa[0]) begin
      w_copia[da_wa[LB:1]] <= '0; r_copia[da_wa[LB:1]] <= '0;
      w_base[da_wa[LB:1]] <= da_wd[2 +: HB]; r_base[da_wa[LB:1]] <= da_wd[2 +: HB];
    end else begin
      if (i_fine) begin
        w_copia[i_l] <= w_giro ? 2'd0 : w_copia[i_l] + 2'd1;
        w_base[i_l] <= w_giro ? d_forma[i_l][2 +: HB] : w_base[i_l] + HB'(d_forma[i_l][27:18]);
      end
      if (esce) begin
        r_copia[sl] <= n_copia;
        r_base[sl] <= n_base;
      end
    end
  end

  // ---------------------------------------------------------------- quale lotto guardare
  logic [NLOT-1:0] ce, chiuso;               // ha un lotto intero; già guardato, aspetta
  logic [2:0]      quanti [NLOT];
  logic            chiudi;                   // il lotto `sl` aspetta
  logic [1:0]      stato_q;
  wire             riguarda = stato != stato_q || j_ap_su;
  always_ff @(posedge clk) stato_q <= stato;
  generate
    for (genvar i = 0; i < NLOT; i++) begin : g_lotto
      wire su = i_fine && i_l == LB'(i), giu = esce && sl == LB'(i);
      always_ff @(posedge clk) begin
        if (rst) begin quanti[i] <= '0; ce[i] <= 1'b0; chiuso[i] <= 1'b0; end
        else begin
          quanti[i] <= quanti[i] + {2'b0, su} - {2'b0, giu};
          ce[i] <= (su && !giu) || (quanti[i] != 0 && !(giu && !su && quanti[i] == 3'd1));     // quanti != 0, già pronto
          if (riguarda) chiuso[i] <= 1'b0;
          else if (chiudi && sl == LB'(i)) chiuso[i] <= 1'b1;
        end
      end
    end
  endgenerate
  assign e_arrivo = i_fine && quanti[i_l] == q_max;

  // il candidato più basso, ad albero: con 64 lotti 6 livelli, invece di una catena
  function automatic logic [LB:0] primo(input logic [NLOT-1:0] c);
    logic [(1<<LB)-1:0]         v;
    logic [(1<<LB)-1:0][LB-1:0] x;
    v = (1 << LB)'(c);
    x = '0;
    for (int s = 0; s < LB; s++)
      for (int n = 0; n < (1 << (LB - 1 - s)); n++) begin
        x[n] = v[2*n] ? x[2*n] : (x[2*n+1] | LB'(1 << s));
        v[n] = v[2*n] | v[2*n+1];
      end
    primo = {v[0], x[0] & {LB{v[0]}}};
  endfunction
  // primo candidato dopo l'ultimo servito, girando. `dopo`: i posti dopo l'ultimo, in un registro che lo segue di un ciclo: fra una scelta e
  // la successiva ne passano almeno due
  function automatic logic [LB:0] scegli(input logic [NLOT-1:0] c, input logic [NLOT-1:0] dopo);
    logic [LB:0]     p, q;
    p = primo(c & dopo);
    q = primo(c);
    scegli = p[LB] ? p : q;
  endfunction
  function automatic logic [NLOT-1:0] oltre(input logic [LB-1:0] ultimo);
    for (int i = 0; i < NLOT; i++) oltre[i] = i > 32'(ultimo);
  endfunction
  logic [NLOT-1:0] sl_dopo;
  always_ff @(posedge clk) sl_dopo <= rst ? oltre('0) : oltre(sl);
  wire [LB:0] cand = scegli(ce & ~chiuso, sl_dopo);

  // ---------------------------------------------------------------- macchina: sceglie, guarda, consegna
  typedef enum logic [2:0] {SCEGLIE, LEGGE, GUARDA, DECIDE, CONSEGNA} fase_t;
  fase_t         fase;
  logic [47:0]   sc;                         // {corsa, k} del lotto scelto
  logic [RB-1:0] ip;
  logic [15:0]   restano;
  logic [HB-1:0] c_base;
  logic          c_copia, c_ferm, c_vuoto, c_stato;
  logic          nuova, passata, aperto, di_stato;       // i confronti fatti in GUARDA
  logic          j_su_q;                     // j_ap è cambiato all'inizio di questo ciclo
  wire [1:0]  s_tipo = sf[1:0];
  wire [15:0] d_corsa = sc[47:32] - corsa;
  wire [31:0] d_k = sc[31:0] - j_ap;         // k - j, modulo 2^32
  wire vecchia = passata || stato == FERMO || (stato == SCOLO && !di_stato);
  wire cambiato = stato != stato_q || j_su_q;               // dopo i confronti; la corsa cambia da fermi, e l'avvio cambia lo stato
  wire decide = fase == DECIDE && !cambiato;
  wire butta = decide && !nuova && vecchia;
  wire entra = decide && !nuova && !vecchia && aperto;
  assign chiudi = decide && (nuova || (!vecchia && !aperto));
  assign esce = butta || entra;
  wire [15:0] s_passi = sf[59:44];
  always_ff @(posedge clk) begin
    sc <= cosa[{sl, r_copia[sl]}];
    nuova <= !d_corsa[15] && d_corsa != 0;
    passata <= d_corsa[15];
    aperto <= d_k[31] || d_k == 0 || (d_k == 1 && s_tipo != T_STATO);       // stato: j >= k; ingresso e fermata: j >= k - 1
    di_stato <= s_tipo == T_STATO;
    j_su_q <= j_ap_su;
    if (rst) begin fase <= SCEGLIE; sl <= '0; end
    else unique case (fase)
      SCEGLIE: if (cand[LB]) begin sl <= cand[LB-1:0]; fase <= LEGGE; end
      LEGGE: fase <= GUARDA;
      GUARDA: fase <= DECIDE;
      DECIDE: begin
        fase <= cambiato ? GUARDA : entra ? CONSEGNA : SCEGLIE;
        c_base <= x_base; c_stato <= s_tipo == T_STATO; c_ferm <= s_tipo == T_FERMATA;
        c_copia <= sc[0] ^ (s_tipo == T_STATO);                  // S(k+1) nella copia (k+1) mod 2, gli ingressi in k mod 2
        c_vuoto <= s_passi == 0;                                 // la fermata, o un lotto che nessun core legge
        ip <= sf[28 +: RB]; restano <= (s_passi == 0) ? 16'd1 : s_passi;
      end
      CONSEGNA: begin
        ip <= ip + 1'b1; restano <= restano - 1'b1;
        if (restano == 1) fase <= SCEGLIE;
      end
    endcase
  end

  // ---------------------------------------------------------------- passi: tabella, riga, parole, cassette
  logic [NP*64-1:0] pw;
  /* verilator lint_off UNUSEDSIGNAL */
  wire [NP*64-1:0] pu = pw;
  /* verilator lint_on UNUSEDSIGNAL */
  generate
    for (genvar i = 0; i < NP; i++) begin : g_tc
      logic [63:0] tc [0:NCON-1];
      always_ff @(posedge clk) begin
        if (tc_we && tc_wa[1:0] == 2'(i)) tc[tc_wa[2 +: RB]] <= tc_wd;
        pw[i*64 +: 64] <= tc[ip];
      end
    end
  endgenerate

  // dati di un passo che lo accompagnano: valido, ultimo del lotto, fermata, senza parole, stato, copia, lotto
  typedef struct packed { logic v, ultimo, ferm, vuoto, stato, copia; logic [LB-1:0] l; } segue_t;
  segue_t e1, e2, e3;
  segue_t e4 [1:DT];                         // accompagna la scrittura nelle cassette
  segue_t ef;
  assign ef = e4[DT];
  // viaggiano sul chip: registri veri, non una memoria a scorrimento (SRL). Con DT >= 2 il numero 1 non c'è: al suo posto le copie dei gruppi
  /* verilator lint_off UNUSEDSIGNAL */
  /* verilator lint_off UNDRIVEN */
  // (vettori interi: ogni core ne scrive solo un pezzo, e fatti a caselle un programma di sintesi li può prendere per una memoria)
  (* shreg_extract = "no" *) logic [DT:1][N-1:0]       cv;
  (* shreg_extract = "no" *) logic [DT:1][N-1:0][11:0] ca;
  (* shreg_extract = "no" *) logic [DT:1][N-1:0][15:0] cd;
  /* verilator lint_on UNDRIVEN */
  /* verilator lint_on UNUSEDSIGNAL */
  (* shreg_extract = "no" *) logic [15:0]  cf [1:DT];
  logic [HB-1:0] e1_base;
  logic [CN-1:0] e2_cv;
  logic [10:0]   e2_core [CN], e2_posto [CN], e3_core [CN], e3_posto [CN];
  logic [4:0]    e2_par [CN];
  logic [CN-1:0] e3_cv;
  logic [15:0]   e3_d [CN];
  logic [511:0]  riga_q;
  logic [CN-1:0] e2_doppia;                  // una corsia dopo va allo stesso core: vale quella (la tabella non lo fa)
  always_comb begin
    e2_doppia = '0;
    for (int i = 0; i < CN; i++) for (int k = i + 1; k < CN; k++) if (e2_cv[k] && e2_core[k] == e2_core[i]) e2_doppia[i] = 1'b1;
  end
  wire [HB-1:0]  riga_a = e1_base + ((e1.ferm || e1.vuoto) ? '0 : HB'(pu[9:0]));
  generate
    for (genvar i = 0; i < 32; i++) begin : g_mem
      logic [15:0] m [0:NRIGHE-1];
      always_ff @(posedge clk) begin
        if (i_v) m[w_base[i_l] + HB'(i_riga)] <= i_d[i*16 +: 16];
        riga_q[i*16 +: 16] <= m[riga_a];
      end
    end
  endgenerate
  always_ff @(posedge clk) begin
    // 1: la tabella ha letto il passo
    e1 <= '{v: fase == CONSEGNA && !rst, ultimo: restano == 1, ferm: c_ferm, vuoto: c_vuoto, stato: c_stato, copia: c_copia, l: sl};
    e1_base <= c_base;
    // 2: la memoria ha letto la riga
    e2 <= rst ? '0 : e1;
    for (int i = 0; i < CN; i++) begin
      e2_cv[i] <= !rst && e1.v && !e1.ferm && !e1.vuoto && pu[10 + 28*i];
      e2_core[i] <= pu[11 + 28*i +: 11];
      e2_posto[i] <= pu[22 + 28*i +: 11];
      e2_par[i] <= pu[33 + 28*i +: 5];
    end
    // 3: parole scelte dalla riga
    e3 <= rst ? '0 : e2;
    e3_cv <= rst ? '0 : e2_cv & ~e2_doppia;
    for (int i = 0; i < CN; i++) begin
      e3_core[i] <= e2_core[i]; e3_posto[i] <= e2_posto[i];
      e3_d[i] <= riga_q[{e2.ferm ? 5'd0 : e2_par[i], 4'b0} +: 16];
    end
    // 4: ogni core prende la sua (al più una per passo), poi altri DT - 1 registri; scritta nella cassetta alla fine dell'ultimo ciclo
    e4[1] <= rst ? '0 : e3;
    cf[1] <= e3_d[0];
    for (int d = 2; d <= DT; d++) begin e4[d] <= rst ? '0 : e4[d-1]; cf[d] <= cf[d-1]; end
    for (int d = 3; d <= DT; d++) begin cv[d] <= rst ? '0 : cv[d-1]; ca[d] <= ca[d-1]; cd[d] <= cd[d-1]; end
  end
  localparam int GB = 4, NG = (N + (1 << GB) - 1) >> GB;     // gruppi di 16 core
  generate
    if (DT == 1) begin : g_diretta
      always_ff @(posedge clk) for (int n = 0; n < N; n++) begin
        cv[1][n] <= 1'b0; ca[1][n] <= '0; cd[1][n] <= '0;
        for (int i = 0; i < CN; i++) if (e3_cv[i] && e3_core[i] == 11'(n)) begin
          cv[1][n] <= !rst; ca[1][n] <= {e3_posto[i], e3.copia}; cd[1][n] <= e3_d[i];
        end
      end
    end else begin : g_gruppi
     for (genvar g = 0; g < NG; g++) begin : g_gruppo
      // le copie sono tutte uguali tranne `v`: senza keep la sintesi ne farebbe una sola, con il filo lungo di prima
      (* keep = "true", shreg_extract = "no" *) logic [CN-1:0]         v;
      (* keep = "true", shreg_extract = "no" *) logic [CN-1:0][GB-1:0] chi;
      (* keep = "true", shreg_extract = "no" *) logic [CN-1:0][11:0]   dove;
      (* keep = "true", shreg_extract = "no" *) logic [CN-1:0][15:0]   dato;
      always_ff @(posedge clk) for (int i = 0; i < CN; i++) begin
        v[i] <= !rst && e3_cv[i] && e3_core[i][10:GB] == (11-GB)'(g);
        chi[i] <= e3_core[i][GB-1:0]; dove[i] <= {e3_posto[i], e3.copia}; dato[i] <= e3_d[i];
      end
      for (genvar n = g << GB; n < N && n < (g + 1) << GB; n++) begin : g_core
        logic        qui_v;
        logic [11:0] qui_a;
        logic [15:0] qui_d;
        always_comb begin                                    // al più una corsia: un OR, senza precedenze
          qui_v = 1'b0; qui_a = '0; qui_d = '0;
          for (int i = 0; i < CN; i++) if (v[i] && chi[i] == GB'(n)) begin qui_v = 1'b1; qui_a |= dove[i]; qui_d |= dato[i]; end
        end
        always_ff @(posedge clk) begin cv[2][n] <= !rst && qui_v; ca[2][n] <= qui_a; cd[2][n] <= qui_d; end
      end
     end
    end
  endgenerate
  assign cw_v = cv[DT];
  generate
    for (genvar n = 0; n < N; n++) begin : g_uscita
      assign cw_a[n] = ca[DT][n];
      assign cw_d[n] = cd[DT][n];
    end
  endgenerate
  assign ferm_w = cf[DT];
  assign pronto_v = ef.v && ef.ultimo && !ef.ferm;
  assign pronto_l = ef.l;
  assign pronto_stato = ef.stato;
  assign ferm_v = ef.v && ef.ferm;
  assign ferm_k0 = ef.copia;                 // per la fermata la copia è k mod 2
  logic scrive;                              // un passo è fra la tabella e le cassette
  always_comb begin
    scrive = e1.v || e2.v || e3.v;
    for (int d = 1; d <= DT; d++) scrive |= e4[d].v;
  end
  assign ferma = fase != CONSEGNA && !scrive && !entra;

  // ---------------------------------------------------------------- crediti: quanti ne deve ogni lotto, uno alla volta
  // Il posto è libero davvero solo quando l'ultima riga è stata letta: il credito parte con la fine della consegna.
  // La scelta sta in un registro (`cs`) prima delle tabelle: un credito ogni due cicli, e un lotto ne costa almeno quattro
  logic [2:0]      deve [NLOT];
  logic [NLOT-1:0] deve_b, cl_dopo;          // deve qualcosa; i posti dopo l'ultimo servito
  logic            cs_v;
  logic [LB-1:0]   cs_l;                     // lotto scelto; resta scritto, è anche l'ultimo servito
  wire [LB:0]      cc = scegli(deve_b, cl_dopo);
  wire             cr_prende = cs_v && (!cr_v || cr_pronto);
  generate
    for (genvar i = 0; i < NLOT; i++) begin : g_deve
      wire [2:0] su = {2'b0, butta && sl == LB'(i)} + {2'b0, ef.v && ef.ultimo && ef.l == LB'(i)};
      always_ff @(posedge clk) deve[i] <= rst ? 3'd0 : deve[i] + su - {2'b0, cr_prende && cs_l == LB'(i)};
      assign deve_b[i] = deve[i] != 0;
    end
  endgenerate
  always_ff @(posedge clk) begin
    cl_dopo <= rst ? oltre('0) : oltre(cs_l);
    if (rst) begin cr_v <= 1'b0; cs_v <= 1'b0; cs_l <= '0; end
    else begin
      if (!cs_v) begin
        cs_v <= cc[LB];
        if (cc[LB]) cs_l <= cc[LB-1:0];
      end else if (cr_prende) cs_v <= 1'b0;
      if (!cr_v || cr_pronto) begin
        cr_v <= cs_v;
        if (cs_v) begin cr_a <= d_capo[cs_l][7:0]; cr_lotto <= d_capo[cs_l][23:8]; end
      end
    end
  end
endmodule
