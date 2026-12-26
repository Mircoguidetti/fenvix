// La raccolta: porta i valori delle code degli XSEND nelle righe dei lotti in uscita, e manda le righe
// (ISA-v4 §5.1; PROGETTO-core-v4.md §2.3).
//
// La guida una tabella fissa di passi (carica4.py): {corsie, ultimo, riga, lotto, quando}; ogni corsia
// {parola, toglie, core, v}. Un passo parte quando l'XSEND emesso al ciclo `quando` del suo periodo è nella coda: lo dice
// il conto dei cicli emessi L + DP cicli fa (`atterra`), nessun segnale torna dai core. Non si ferma per altri motivi: il
// posto nella memoria di uscita (Q copie per lotto) lo garantisce il credito.
// Fra la raccolta e le code dei core ci sono DT registri all'andata (`x_togli`) e DT al ritorno (`x_testa`): la sintesi può
// spandere i due segnali su tutto il chip. Con DT >= 2 il primo registro dell'andata e l'ultimo del ritorno sono di gruppi di 16 core, così nessun
// registro arriva a più di 16 core. La tabella non cambia; il caricatore aggiunge DT al conto delle code, 2 DT allo scambio (altri DT li aggiunge la consegna).
module fnx4_raccolta #(
  parameter int N = 9, parameter int CN = 8, parameter int DT = 1, parameter int NLOT = 64, parameter int NRAC = 4096, parameter int NRIGHE = 1024
) (
  input  logic        clk, rst,
  input  logic        prep_inizio,
  input  logic [31:0] j, input logic [15:0] corsa,
  input  logic        atterra, atterra_fine,
  input  logic [$clog2(NRAC):0] n_passi,
  input  logic [2:0]  q_max,
  // code dei core
  input  logic [15:0] x_testa [N],
  output logic [N-1:0] x_togli,
  // un lotto è completo
  output logic        partito_v, output logic [$clog2(NLOT)-1:0] partito_l,
  output logic        vuota,                 // tutti i passi dei periodi emessi sono fatti
  // tabelle, scritte dall'host a motore fermo
  input  logic        tr_we, input logic [$clog2(NRAC)+1:0] tr_wa, input logic [63:0] tr_wd,   // {passo, pezzo}
  input  logic        dp_we, input logic [$clog2(NLOT):0] dp_wa, input logic [63:0] dp_wd,     // {lotto, parte}
  // righe in uscita
  output logic        tx_v, input logic tx_pronto,
  output logic [7:0]  tx_a,                  // FPGA che riceve, 255 l'host
  output logic [15:0] tx_lotto,              // numero del lotto per chi riceve
  output logic [15:0] tx_corsa,
  output logic [31:0] tx_k,
  output logic [7:0]  tx_riga,
  output logic        tx_ultima,
  output logic [511:0] tx_d
);
  localparam int LB = $clog2(NLOT), RB = $clog2(NRAC), HB = $clog2(NRIGHE);
  localparam int BT = 33 + 18 * CN;          // bit di un passo
  localparam int NP = (BT + 63) / 64;        // pezzi da 64 bit
  localparam int FB = LB + 2;                // lotti da mandare: al più NLOT x 4
  localparam int NB = N > 1 ? $clog2(N) : 1; // bit che bastano per il numero di un core

  // ---------------------------------------------------------------- tabella dei passi
  // I passi si leggono in anticipo e aspettano in fila: `q[0]` è quello che può partire, `q[1]` serve per decidere del ciclo dopo. Un posto
  // liberato torna pieno dopo 4 cicli e può partire un passo ogni ciclo: con 5 posti ce ne sono sempre due pronti. Quando `prep_inizio` riparte dal primo, l'emissione dei core è molto più lontana di così.
  typedef struct packed { logic finale; logic [NP*64-1:0] d; } letto_t;
  logic [RB-1:0]    ia;                      // passo da leggere
  logic [2:0]       impegnati;               // passi in fila o in viaggio verso la fila
  logic             l1_v, l2_v, l1_fin;
  logic [NP*64-1:0] pw;
  letto_t           l2;
  logic [2:0]       nq;                      // passi in fila
  /* verilator lint_off UNUSEDSIGNAL */
  letto_t           q [0:4];                 // l'ultimo pezzo ha bit non usati
  /* verilator lint_on UNUSEDSIGNAL */
  wire              svuota = rst || prep_inizio;
  wire              parte;
  wire              legge = impegnati < 5 && n_passi != 0;
  wire              ia_fin = {1'b0, ia} + 1'b1 == n_passi;
  generate
    for (genvar i = 0; i < NP; i++) begin : g_tr
      logic [63:0] tr [0:NRAC-1];
      always_ff @(posedge clk) begin
        if (tr_we && tr_wa[1:0] == 2'(i)) tr[tr_wa[2 +: RB]] <= tr_wd;
        pw[i*64 +: 64] <= tr[ia];
      end
    end
  endgenerate
  wire [2:0] nq_dopo = nq - {2'b0, parte};   // posti occupati dopo la partenza: il passo letto va lì
  always_ff @(posedge clk) begin
    l1_fin <= ia_fin; l2 <= '{finale: l1_fin, d: pw};
    for (int i = 0; i < 5; i++)
      if (l2_v && nq_dopo == 3'(i)) q[i] <= l2;
      else if (parte && i < 4) q[i] <= q[i + 1];
    if (svuota) begin ia <= '0; l1_v <= 1'b0; l2_v <= 1'b0; nq <= '0; impegnati <= '0; end
    else begin
      if (legge) ia <= ia_fin ? '0 : ia + 1'b1;
      l1_v <= legge; l2_v <= l1_v;
      nq <= nq_dopo + {2'b0, l2_v};
      impegnati <= impegnati + {2'b0, legge} - {2'b0, parte};
    end
  end
  wire [NP*64-1:0] pu = q[0].d;
  wire             finale = q[0].finale;
  wire [LB-1:0] p_lotto = pu[16 +: LB];
  wire [7:0]    p_riga = pu[29:22];
  wire          p_ultimo = pu[32];

  // ---------------------------------------------------------------- quando si può: cicli atterrati contro `quando`
  logic [15:0]       ta;                     // cicli atterrati del periodo che sta atterrando
  logic signed [2:0] rel;                    // periodo che atterra meno periodo dei passi (-1: i passi sono avanti)
  logic [31:0]       kw;                     // Vcycle dei passi
  // `pronto`: il passo in testa può partire in questo ciclo, deciso nel ciclo prima. Vuol dire rel > 0, o rel == 0 e ta > quando
  logic              pronto;
  assign parte = pronto && !prep_inizio;
  wire signed [2:0]  rel_n = rel + (atterra_fine ? 3'sd1 : 3'sd0) - ((parte && finale) ? 3'sd1 : 3'sd0);
  logic [1:0]        oltre;                  // il ta del ciclo dopo supera `quando` della testa, e di quello dietro
  always_comb for (int i = 0; i < 2; i++)
    oltre[i] = atterra ? !atterra_fine && ta >= q[i].d[15:0] : ta > q[i].d[15:0];
  always_ff @(posedge clk) begin
    // un programma senza passi non deve muovere il conto dei periodi: quello caricato dopo partirebbe a motore fermo
    if (svuota || n_passi == 0) begin ta <= '0; rel <= '0; kw <= j; pronto <= 1'b0; end
    else begin
      if (atterra) ta <= atterra_fine ? '0 : ta + 1'b1;
      rel <= rel_n;
      if (parte && finale) kw <= kw + 1;
      pronto <= rel_n > 0 || (rel_n == 0 && (parte ? oltre[1] : oltre[0]));
    end
  end

  // ---------------------------------------------------------------- il passo che parte viaggia con i suoi valori
  typedef struct packed {
    logic             v, ultimo;
    logic [LB-1:0]    lotto;
    logic [7:0]       riga;
    logic [31:0]      k;
    logic [18*CN-1:0] corsie;                // {parola [17:13], toglie [12], core [11:1], v [0]}
  } passo_t;
  // registri veri, non una memoria a scorrimento (SRL): `togli` e `testa` viaggiano sul chip, e da `passo` parte la scelta fra i core
  (* shreg_extract = "no" *) passo_t       passo [1:2*DT];
  // con DT >= 2 non ci sono togli[1] e testa[DT]: al loro posto i registri dei gruppi
  /* verilator lint_off UNUSEDSIGNAL */
  /* verilator lint_off UNDRIVEN */
  // (vettori interi: fatti a caselle un programma di sintesi li può prendere per una memoria)
  (* shreg_extract = "no" *) logic [DT:1][N-1:0]       togli;
  (* shreg_extract = "no" *) logic [DT:1][N-1:0][15:0] testa;
  /* verilator lint_on UNDRIVEN */
  /* verilator lint_on UNUSEDSIGNAL */
  localparam int GB = 4, NG = (N + (1 << GB) - 1) >> GB;     // gruppi di 16 core
  logic [15:0]  valore [CN];                 // il valore di ogni corsia, insieme a passo[2*DT]
  logic         in_viaggio;
  always_ff @(posedge clk) begin
    passo[1] <= '{v: parte, ultimo: p_ultimo, lotto: p_lotto, riga: p_riga, k: kw, corsie: pu[33 +: 18*CN]};
    for (int d = 3; d <= DT; d++) togli[d] <= rst ? '0 : togli[d-1];
    for (int d = 2; d < DT; d++) testa[d] <= testa[d-1];
    for (int d = 2; d <= 2 * DT; d++) passo[d] <= passo[d-1];
    if (rst) for (int d = 1; d <= 2 * DT; d++) passo[d].v <= 1'b0;
  end
  always_ff @(posedge clk) for (int n = 0; n < N; n++) testa[1][n] <= x_testa[n];
  generate
    if (DT == 1) begin : g_diretta
      always_ff @(posedge clk) for (int n = 0; n < N; n++) begin
        togli[1][n] <= 1'b0;
        for (int i = 0; i < CN; i++)
          if (!rst && parte && pu[33 + 18*i] && pu[34 + 18*i +: 11] == 11'(n) && pu[45 + 18*i]) togli[1][n] <= 1'b1;
      end
      always_comb for (int i = 0; i < CN; i++)
        valore[i] = ({1'b0, p.corsie[18*i + 1 +: 11]} < 12'(N)) ? testa[1][p.corsie[18*i + 1 +: NB]] : 16'd0;
    end else begin : g_gruppi
      logic [15:0] scelto [NG][CN];          // il valore del gruppo, se è lui; se no zero
      for (genvar g = 0; g < NG; g++) begin : g_gruppo
        // andata: quali corsie tolgono un valore in questo gruppo, e da quale core. Senza keep la sintesi farebbe una copia sola di `chi`
        (* keep = "true", shreg_extract = "no" *) logic [CN-1:0]         v;
        (* keep = "true", shreg_extract = "no" *) logic [CN-1:0][GB-1:0] chi;
        always_ff @(posedge clk) for (int i = 0; i < CN; i++) begin
          v[i] <= !rst && parte && pu[33 + 18*i] && pu[45 + 18*i] && pu[34 + GB + 18*i +: 11 - GB] == (11-GB)'(g);
          chi[i] <= pu[34 + 18*i +: GB];
        end
        for (genvar n = g << GB; n < N && n < (g + 1) << GB; n++) begin : g_core
          always_ff @(posedge clk) begin
            togli[2][n] <= 1'b0;
            for (int i = 0; i < CN; i++) if (!rst && v[i] && chi[i] == GB'(n)) togli[2][n] <= 1'b1;
          end
        end
        // ritorno: ogni corsia sceglie fra i 16 del gruppo, e un ciclo dopo fra i gruppi. `da` va insieme a passo[2*DT-1], `suo` a passo[2*DT]
        (* keep = "true", shreg_extract = "no" *) logic [CN-1:0][GB-1:0] da;
        logic [CN-1:0]     suo;
        logic [15:0]       del_gruppo [CN];
        logic [15:0]       vicini [1 << GB];
        for (genvar n = 0; n < 1 << GB; n++) begin : g_vicino
          if ((g << GB) + n < N) begin : g_core assign vicini[n] = testa[DT-1][(g << GB) + n]; end
          else begin : g_nessuno assign vicini[n] = '0; end      // un numero che non è di un core dà zero
        end
        always_ff @(posedge clk) for (int i = 0; i < CN; i++) begin
          da[i] <= passo[2*DT-2].corsie[18*i + 1 +: GB];
          suo[i] <= passo[2*DT-1].corsie[18*i + 1 + GB +: 11 - GB] == (11-GB)'(g);
          del_gruppo[i] <= vicini[da[i]];
        end
        for (genvar i = 0; i < CN; i++) begin : g_corsia
          assign scelto[g][i] = suo[i] ? del_gruppo[i] : '0;
        end
      end
      always_comb for (int i = 0; i < CN; i++) begin
        valore[i] = '0;
        for (int g = 0; g < NG; g++) valore[i] |= scelto[g][i];
      end
    end
  endgenerate
  assign x_togli = togli[DT];
  always_comb begin
    in_viaggio = 1'b0;
    for (int d = 1; d <= 2 * DT; d++) in_viaggio |= passo[d].v;
  end
  wire passo_t p = passo[2*DT];

  // ---------------------------------------------------------------- stadio 1: valori delle corsie
  logic          a_v, a_ultimo;
  logic [LB-1:0] a_lotto;
  logic [7:0]    a_riga;
  logic [31:0]   a_k;
  logic [CN-1:0] a_dove [32];                // per ogni parola della riga, la corsia che la scrive (l'ultima, se sono più d'una)
  logic [15:0]   a_cd [CN];
  logic [CN-1:0] p_doppia;                   // una corsia dopo scrive la stessa parola: vale quella (la tabella non lo fa)
  always_comb begin
    p_doppia = '0;
    for (int i = 0; i < CN; i++) for (int k = i + 1; k < CN; k++)
      if (p.corsie[18*k] && p.corsie[18*k + 13 +: 5] == p.corsie[18*i + 13 +: 5]) p_doppia[i] = 1'b1;
  end
  always_ff @(posedge clk) begin
    a_v <= p.v && !rst;
    a_ultimo <= p.ultimo; a_lotto <= p.lotto; a_riga <= p.riga; a_k <= p.k;
    for (int i = 0; i < CN; i++) begin
      a_cd[i] <= valore[i];
      for (int w = 0; w < 32; w++) a_dove[w][i] <= p.corsie[18*i] && p.corsie[18*i + 13 +: 5] == 5'(w) && !p_doppia[i];
    end
  end

  // ---------------------------------------------------------------- partenze: {righe, base} e {numero per chi riceve, a chi}
  logic [23:0] d_forma [0:NLOT-1];
  logic [23:0] d_capo [0:NLOT-1];
  logic [1:0]  copia [0:NLOT-1];             // copia (0 .. Q-1) che si sta riempiendo
  logic [HB-1:0] inizio [0:NLOT-1];          // la sua prima riga
  always_ff @(posedge clk) begin
    if (dp_we && !dp_wa[0]) d_forma[dp_wa[LB:1]] <= dp_wd[23:0];
    if (dp_we && dp_wa[0]) d_capo[dp_wa[LB:1]] <= dp_wd[23:0];
  end
  // i valori del lotto si leggono con il passo (`p`), un ciclo prima di usarli; se il passo davanti li sta cambiando si prendono quelli nuovi
  logic [1:0]    a_copia;
  logic [HB-1:0] a_inizio, a_base;
  logic [7:0]    a_righe;
  wire a_giro = {1'b0, a_copia} + 3'd1 == q_max;
  wire [1:0]    copia_n = a_giro ? 2'd0 : a_copia + 2'd1;
  wire [HB-1:0] inizio_n = a_giro ? a_base : a_inizio + HB'(a_righe);
  wire          a_cambia = a_v && a_ultimo && a_lotto == p.lotto;
  always_ff @(posedge clk) begin
    a_copia <= a_cambia ? copia_n : copia[p.lotto];
    a_inizio <= a_cambia ? inizio_n : inizio[p.lotto];
    a_base <= d_forma[p.lotto][HB-1:0]; a_righe <= d_forma[p.lotto][23:16];
  end
  always_ff @(posedge clk) begin
    if (dp_we && !dp_wa[0]) begin copia[dp_wa[LB:1]] <= '0; inizio[dp_wa[LB:1]] <= dp_wd[HB-1:0]; end
    else if (a_v && a_ultimo) begin
      copia[a_lotto] <= copia_n;
      inizio[a_lotto] <= inizio_n;
    end
  end

  // ---------------------------------------------------------------- stadio 2: scrittura nella memoria di uscita
  logic          b_v, b_ultimo;
  logic [LB-1:0] b_lotto;
  logic [HB-1:0] b_ind, b_inizio;
  logic [31:0]   b_k, b_we;
  logic [511:0]  b_d;
  logic [511:0]  riga_n;
  always_comb begin
    riga_n = '0;
    for (int w = 0; w < 32; w++) for (int i = 0; i < CN; i++) if (a_dove[w][i]) riga_n[w*16 +: 16] |= a_cd[i];
  end
  always_ff @(posedge clk) begin
    b_v <= a_v && !rst; b_ultimo <= a_ultimo; b_lotto <= a_lotto; b_k <= a_k;
    b_inizio <= a_inizio;
    b_ind <= a_inizio + HB'(a_riga);
    for (int w = 0; w < 32; w++) b_we[w] <= a_dove[w] != 0;
    b_d <= riga_n;
  end
  assign partito_v = b_v && b_ultimo;
  assign partito_l = b_lotto;
  assign vuota = (n_passi == 0 || (rel == 0 && ta == 0)) && !in_viaggio && !a_v && !b_v;

  logic [HB-1:0] m_ra;
  logic          m_en;
  logic [511:0]  m_q;
  generate
    for (genvar i = 0; i < 32; i++) begin : g_mem
      logic [15:0] m [0:NRIGHE-1];
      always_ff @(posedge clk) begin
        if (b_v && b_we[i]) m[b_ind] <= b_d[i*16 +: 16];
        if (m_en) m_q[i*16 +: 16] <= m[m_ra];
      end
    end
  endgenerate

  // ---------------------------------------------------------------- lotti pronti da mandare, in ordine
  logic [LB+HB+15+32:0] fl [0:(1<<FB)-1];    // {corsa, k, prima riga, lotto}
  logic [FB:0] fw, fr;
  always_ff @(posedge clk) begin
    if (partito_v) fl[fw[FB-1:0]] <= {corsa, b_k, b_inizio, b_lotto};
    if (rst) fw <= '0; else if (partito_v) fw <= fw + 1'b1;
  end
  // La testa della fila sta in due registri: `h1` la legge, `h2` ha anche la forma del lotto e a chi va. La riga da leggere (`m_ra`) e se è
  // l'ultima si preparano un ciclo prima. Le righe escono 2 cicli dopo di quando la fila le ha, senza buchi fra un lotto e l'altro.
  logic          h1_v, h2_v;
  logic [LB-1:0] h1_lotto;
  logic [HB-1:0] h1_inizio;
  logic [15:0]   h1_corsa, h2_corsa, h2_lotto;
  logic [31:0]   h1_k, h2_k;
  logic [7:0]    h2_righe, h2_a;
  logic [7:0]    riga;                       // riga del lotto in testa che si legge adesso
  logic          ultima_r;                   // è l'ultima
  wire  scorre = !tx_v || tx_pronto;
  wire  h2_prende = !h2_v || (scorre && ultima_r);
  wire  h1_prende = !h1_v || h2_prende;
  wire [7:0] h1_righe = d_forma[h1_lotto][23:16];
  assign m_en = scorre && h2_v;
  always_ff @(posedge clk) begin
    if (rst) begin fr <= '0; h1_v <= 1'b0; h2_v <= 1'b0; tx_v <= 1'b0; end
    else begin
      if (h1_prende) begin h1_v <= fw != fr; if (fw != fr) fr <= fr + 1'b1; end
      if (h2_prende) h2_v <= h1_v;
      if (scorre) tx_v <= h2_v;
    end
    if (h1_prende) {h1_corsa, h1_k, h1_inizio, h1_lotto} <= fl[fr[FB-1:0]];
    if (h2_prende) begin
      h2_corsa <= h1_corsa; h2_k <= h1_k; h2_righe <= h1_righe; {h2_lotto, h2_a} <= d_capo[h1_lotto];
      riga <= '0; m_ra <= h1_inizio; ultima_r <= h1_righe == 8'd1;
    end else if (scorre) begin
      riga <= riga + 1'b1; m_ra <= m_ra + 1'b1; ultima_r <= riga + 8'd2 == h2_righe;
    end
    if (m_en) begin
      tx_a <= h2_a; tx_lotto <= h2_lotto; tx_corsa <= h2_corsa; tx_k <= h2_k; tx_riga <= riga; tx_ultima <= ultima_r;
    end
  end
  assign tx_d = m_q;
endmodule
