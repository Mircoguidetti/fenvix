// Il passo della FPGA: a ogni ciclo vero decide se i core emettono (ISA-v4 §2.6, §5.2-5.4; PROGETTO-core-v4.md §2.2).
//
// Tiene il tempo logico (j, t), l'agenda (scadenze e crediti, in ordine di ciclo), la fermata, la pausa e lo scolo.
// La decisione `via` di un ciclo n arriva ai core al ciclo n + DP (DP >= 1 registri, uguali per tutti).
//
// Fine del periodo: dopo l'ultimo ciclo del periodo j resta `da_chiudere`; si chiude appena c'è la parola della fermata
// di j (se il programma l'ha): j aumenta, e o la corsa è finita (N o maschera) o nello stesso ciclo parte il ciclo 0 del
// periodo dopo. Se tutto è pronto fra due periodi non c'è nessun ciclo vuoto.
module fnx4_passo #(
  parameter int L = 14, parameter int DP = 2, parameter int HMAX = 0,
  parameter int NLOT = 64, parameter int NAG = 256
) (
  input  logic        clk, rst,
  // comandi e registri scritti dall'host, a motore fermo
  input  logic        avvio,
  input  logic [15:0] vcpl,
  input  logic [31:0] n_vcycle,
  input  logic [15:0] maschera,
  input  logic        fermi,                 // ingressi fermi: non si aspettano
  input  logic        ha_fermata,
  input  logic [2:0]  q_max,                 // Q
  input  logic [$clog2(NAG):0] n_agenda,
  input  logic [$clog2(NLOT):0] n_stato,     // lotti di stato in arrivo
  input  logic        j_we, input logic [31:0] j_wd,
  input  logic        ag_we, input logic [$clog2(NAG)-1:0] ag_wa, input logic [23:0] ag_wd,
  // eventi dei lotti
  input  logic        pronto_v,  input logic [$clog2(NLOT)-1:0] pronto_l, input logic pronto_stato,   // entrato nelle cassette
  input  logic        partito_v, input logic [$clog2(NLOT)-1:0] partito_l,                            // raccolto per intero
  input  logic        cred_v,    input logic [$clog2(NLOT)-1:0] cred_l,                               // copia presa o buttata
  input  logic        ferm_v, ferm_k0, input logic [15:0] ferm_w,                                     // parola della fermata
  input  logic        racc_vuota, cons_ferma,
  // verso la macchina
  output logic [1:0]  stato,                 // 0 fermo, 1 preparazione, 2 corsa, 3 scolo
  output logic        attivo,                // motore non fermo; si spegne un ciclo dopo `stato`
  output logic        prep_inizio,
  // quello che i core vedono dal ciclo dopo: chi li usa ne tiene un registro per core (fnx4_macchina.sv)
  output logic        attivo_d, prep_inizio_d, prep_fine_d,
  output logic        av_d, fine_d,          // av, fine: i core emettono in questo ciclo, è l'ultimo del periodo
  output logic        atterra, atterra_fine, // `via` di L + DP - 1 cicli fa: alla raccolta
  output logic [31:0] j, j_ap,               // Vcycle in corso; lo stesso per l'apertura dei lotti (in ritardo di DP cicli)
  output logic        j_ap_su,               // j_ap cambia alla fine di questo ciclo
  output logic [31:0] fatti,
  output logic [15:0] t, parola,
  input  logic [$clog2(NLOT)-1:0] v_l, output logic [2:0] v_n      // conti del credito, per l'host
);
  localparam logic [1:0] FERMO = 0, PREP = 1, CORSA = 2, SCOLO = 3;
  localparam int LB = $clog2(NLOT), AB = $clog2(NAG);
  localparam int NPREP = 4;
  localparam int PAUSA = (HMAX > 1) ? HMAX - 1 : 0;            // cicli di pausa dopo il primo (§5.3: almeno hmax e almeno 1)
  localparam int NSCOLO = DP + L + HMAX + 4;                   // pipeline, rete e raccolta dell'ultimo ciclo emesso
  localparam int D = DP + L;

  // ---------------------------------------------------------------- agenda: {ingresso, tipo, lotto, ciclo}
  // From 28/12/2026 the entry after the one in hand is ready in a register, with the place of the one after it: the decision chooses between registers and does not read the
  // agenda in the same cycle (docs/rtl-fpga/clock-250/PIANO-3.md §3). No cycle changes. In the LUTs: a block RAM would answer a cycle later
  (* ram_style = "distributed" *) logic [23:0] ag [0:NAG-1];
  logic [23:0]   voce, voce_dopo;            // voce in esame, e quella dopo
  logic          ultima, ultima_dopo;        // è l'ultima dell'agenda
  logic [AB-1:0] ia;                         // posto della voce dopo ancora
  logic [1:0]    avanti;                     // periodi già scorsi per intero, oltre a quello che si emette: 0, 1 o 2
  logic          primo_giro;                 // le voci in esame sono del primo periodo della corsa
  wire           e_credito = voce[22];
  wire           e_ingresso = voce[23];
  wire [LB-1:0]  lv = voce[16 +: LB];

  // ---------------------------------------------------------------- conti dei lotti
  logic [2:0] pronti   [NLOT];               // arrivi: copie entrate e non ancora usate dall'agenda
  logic [2:0] occupati [NLOT];               // partenze: prenotate o in viaggio
  logic [2:0] viaggio  [NLOT];               // partenze: in viaggio (di cui non è tornato il credito)
  logic [NLOT-1:0] si_pronto, si_posto;      // for each lot, already looked at: pronti != 0, occupati < q_max (q_max changes only with the engine stopped)
  wire        lib_attesa = (e_ingresso && fermi) || (primo_giro && !e_ingresso) || si_pronto[lv];
  wire        lib_credito = si_posto[lv];
  wire        agenda_c = n_agenda != 0;
  wire        esamina = (stato == PREP && !prep_inizio || stato == CORSA) && agenda_c && avanti != 2'd2;
  wire        passa = esamina && (e_credito ? lib_credito : lib_attesa);
  wire        prende = passa && !e_credito && !(e_ingresso && fermi) && !(primo_giro && !e_ingresso);
  // stopped, or on the way to stop: entry 0 waits in `voce_dopo`; it goes into `voce` in the first cycle of the preparation, like before
  wire        ia_ultima = ({1'b0, ia} + 1'b1) == n_agenda;
  wire        riposo = stato == FERMO || stato == SCOLO;
  wire        scorre = prep_inizio || passa;
  always_ff @(posedge clk) begin
    if (ag_we) ag[ag_wa] <= ag_wd;
    if (scorre) begin voce <= voce_dopo; ultima <= ultima_dopo; end
    if (scorre || riposo) begin voce_dopo <= ag[ia]; ultima_dopo <= ia_ultima; end
    if (rst || (riposo && !(stato == FERMO && avvio))) ia <= '0;
    else if (scorre || riposo) ia <= ia_ultima ? '0 : ia + 1'b1;
  end
  generate
    for (genvar i = 0; i < NLOT; i++) begin : g_lotto
      wire pr_su = pronto_v && pronto_l == LB'(i), pr_giu = prende && lv == LB'(i);
      wire oc_su = passa && e_credito && lv == LB'(i);
      wire vi_su = partito_v && partito_l == LB'(i), cr = cred_v && cred_l == LB'(i);
      wire [2:0] vi_n = viaggio[i] + {2'b0, vi_su} - {2'b0, cr};
      wire [2:0] pr_n = (rst || prep_inizio) ? 3'd0 : pronti[i] + {2'b0, pr_su} - {2'b0, pr_giu};
      // all'avvio le prenotazioni di un periodo mai fatto si buttano, le copie in viaggio restano
      wire [2:0] oc_n = rst ? 3'd0 : prep_inizio ? vi_n : occupati[i] + {2'b0, oc_su} - {2'b0, cr};
      always_ff @(posedge clk) begin
        pronti[i] <= pr_n; si_pronto[i] <= pr_n != 0;
        occupati[i] <= oc_n; si_posto[i] <= oc_n < q_max;
        viaggio[i] <= rst ? 3'd0 : vi_n;
      end
    end
  endgenerate
  assign v_n = viaggio[v_l];

  // ---------------------------------------------------------------- fermata: due posti, scelti da k mod 2
  logic [1:0]  f_v, f_ferma;
  logic [15:0] f_w [0:1];

  // ---------------------------------------------------------------- decisione
  logic        da_chiudere;                  // il periodo j è stato emesso tutto, il Vcycle j non è ancora chiuso
  logic        in_pausa, p_finita;           // p_finita: p_cnt == 0
  logic [15:0] p_cnt, s_cnt, pcnt;
  logic [31:0] n_resta;                      // Vcycle che mancano alla fine di questa corsa, compreso quello in corso
  logic        n_ultimo;                     // n_resta == 1
  wire chiude = stato == CORSA && da_chiudere && (!ha_fermata || f_v[j[0]]);
  wire basta = (ha_fermata && f_ferma[j[0]]) || n_ultimo;
  wire blocca = agenda_c && avanti == 2'd0 && voce[15:0] == t;          // la voce in esame non è mai dietro a t
  wire via = stato == CORSA && (!da_chiudere || (chiude && !basta)) && !blocca && !(in_pausa && !p_finita);
  wire via_fine = via && t == vcpl - 1'b1;

  // viaggiano sul chip: registri veri, che la sintesi può spandere e copiare, non una memoria a scorrimento (SRL), che sta in un
  // punto solo. L'attributo è per Vivado, il reset per Yosys, che l'attributo non lo guarda
  (* shreg_extract = "no" *) logic [D-1:0] r_via, r_fine;
  (* shreg_extract = "no" *) logic [DP-1:0] r_j;
  always_ff @(posedge clk) begin
    r_via  <= rst ? '0 : D'({r_via, via});
    r_fine <= rst ? '0 : D'({r_fine, via_fine});
    r_j    <= rst ? '0 : DP'({r_j, chiude});
  end
  // l'ultimo dei DP registri è quello di ogni core
  assign av_d = !rst && (DP == 1 ? via : r_via[(DP > 1 ? DP : 2) - 2]);
  assign fine_d = !rst && (DP == 1 ? via_fine : r_fine[(DP > 1 ? DP : 2) - 2]);
  assign atterra = r_via[D-1];
  assign atterra_fine = r_via[D-1] && r_fine[D-1];
  assign j_ap_su = r_j[DP-1];

  // ---------------------------------------------------------------- lotti di stato da aspettare prima di fermarsi (§2.6 punto 4)
  logic signed [LB+3:0] attesi;              // stati di Vcycle chiusi, meno quelli entrati (può essere un attimo negativo)
  wire signed [LB+3:0] n_stato_s = $signed({3'b0, n_stato});

  // `attivo` è un registro, che si accende con `stato` e si spegne un ciclo dopo: così la copia di ogni core nasce da poca logica e il
  // filo lungo sta fra due registri
  assign attivo_d = !rst && (stato != FERMO || avvio);
  assign prep_inizio_d = !rst && stato == FERMO && avvio;
  logic  quasi;                              // penultimo ciclo della preparazione
  assign prep_fine_d = !rst && quasi;
  always_ff @(posedge clk) begin
    attivo <= attivo_d;
    prep_inizio <= prep_inizio_d;             // the first cycle with stato == PREP, pcnt == 0
    quasi <= !rst && stato == PREP && pcnt == 16'(NPREP - 3);
  end
  wire   prep_fine = stato == PREP && pcnt == 16'(NPREP - 1);
  always_ff @(posedge clk) begin
    if (rst) begin
      stato <= FERMO; j <= '0; j_ap <= '0; fatti <= '0; t <= '0; parola <= '0; pcnt <= '0; f_v <= '0; f_ferma <= '0;
      da_chiudere <= 1'b0; in_pausa <= 1'b0; p_cnt <= '0; p_finita <= 1'b1; s_cnt <= '0; n_resta <= '0; n_ultimo <= 1'b0; attesi <= '0; avanti <= '0;
      primo_giro <= 1'b0;
    end else begin
      // agenda
      if (prep_inizio) begin avanti <= '0; primo_giro <= 1'b1; end
      else begin
        avanti <= avanti + {1'b0, passa && ultima} - {1'b0, via_fine && agenda_c};
        if (passa && ultima) primo_giro <= 1'b0;
      end
      // fermata
      if (prep_inizio) f_v <= '0;
      else begin
        if (chiude) f_v[j[0]] <= 1'b0;
        if (ferm_v) begin f_v[ferm_k0] <= 1'b1; f_w[ferm_k0] <= ferm_w; f_ferma[ferm_k0] <= |(ferm_w & maschera); end
      end
      attesi <= prep_inizio ? '0 : attesi + (chiude ? n_stato_s : '0) - $signed({{(LB+3){1'b0}}, pronto_v && pronto_stato});
      // numero del Vcycle
      if (stato == FERMO) begin
        if (j_we) begin j <= j_wd; j_ap <= j_wd; end
      end else begin
        if (chiude) j <= j + 1;
        if (j_ap_su) j_ap <= j_ap + 1;
      end
      // passo
      unique case (stato)
        FERMO: if (avvio) begin stato <= PREP; pcnt <= '0; end
        PREP: begin
          pcnt <= pcnt + 1'b1;
          t <= '0; da_chiudere <= 1'b0; in_pausa <= 1'b0; p_cnt <= '0; p_finita <= 1'b1; n_resta <= n_vcycle; n_ultimo <= n_vcycle == 1;
          if (prep_fine) stato <= CORSA;
        end
        CORSA: begin
          if (chiude) begin
            n_resta <= n_resta - 1; n_ultimo <= n_resta == 2; fatti <= fatti + 1; da_chiudere <= 1'b0;
            if (ha_fermata) parola <= f_w[j[0]];
            if (basta) begin stato <= SCOLO; s_cnt <= 16'(NSCOLO); end
          end
          if (via) begin
            in_pausa <= 1'b0;
            t <= via_fine ? '0 : t + 1'b1;
            if (via_fine) da_chiudere <= 1'b1;
          end else if (!in_pausa) begin in_pausa <= 1'b1; p_cnt <= 16'(PAUSA); p_finita <= PAUSA == 0; end
          else if (!p_finita) begin p_cnt <= p_cnt - 1'b1; p_finita <= p_cnt == 1; end
        end
        SCOLO: begin
          if (s_cnt != 0) s_cnt <= s_cnt - 1'b1;
          else if (racc_vuota && cons_ferma && attesi == 0) stato <= FERMO;
        end
      endcase
    end
  end

  initial if (DP < 1 || L < 3 || NPREP < 3) $fatal(1, "fnx4_passo: servono DP >= 1, L >= 3 e NPREP >= 3");
endmodule
